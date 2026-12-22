import { Client, Databases, ID, Query } from 'node-appwrite';
import { createLogger } from '../utils/helpers/logger.js';
import { Pinecone } from '@pinecone-database/pinecone';
import { retry } from '../utils/helpers/retry.js';
import { config } from '../config/env.js';
import { OpenAI } from 'openai';
import pLimit from 'p-limit';

const CONCURRENCY = 5; // Reduced for API safety
const limit = pLimit(CONCURRENCY);

const UI_TO_META = {
  men:         'Male',
  women:       'Female',
  'non-binary':'Non-binary',
};

const DEFAULT_PREFS = Object.values(UI_TO_META);      // ['Male','Female','Non-binary']
const OPEN_OR_NONE  = /^(open to all|prefer not to say)$/i;

export class PineconeService {
  constructor(client) {
    this.client = client;
    this.db = new Databases(client);
    this.logger = createLogger();
    this.openai = new OpenAI({apiKey: config.openAI.apiKey, organization: config.openAI.organization });
    this.pinecone = new Pinecone({ apiKey: config.pinecone.apiKey });
  }

  /**
   * Accept User List and process individual user data
   */
  async processUserChunk(databases, userDocs, log, error) {
    const vectors = [];
    let errors = 0;

    await Promise.allSettled(userDocs.map(userDoc =>
      limit(async () => {
        try {
          const vector = await this.processSingleUser(databases, userDoc, log);
          if (vector) vectors.push(vector);
        } catch (err) {
          errors++;
          error(`User ${userDoc.$id} error:`, err.message);
        }
      })
    )); 

    return { vectors, errors };
  }

  async upserts(vectors) {
    return this.pinecone.index(config.pinecone.index).namespace(config.pinecone.namespace).upsert(vectors)
  }

  async query(embedding, filter) {
    return this.pinecone.index(config.pinecone.index).namespace(config.pinecone.namespace).query({ topK: 50, vector: embedding, filter, includeMetadata: true });
  }

  /**
   * Accept individual user data
   */
  async processSingleUser(databases, userDoc, log) {
    log(`processSingleUser ${JSON.stringify(userDoc)}`)
    const prefs = await databases.getDocument(
      config.db.id,
      config.db.collections.preferences,
      userDoc.$id
    ).catch(() => null);
  
    if (!prefs) {
      log(`Skipping prefs ${prefs.$id} - missing preferences`);
      return null;
    } else {
      log(`prefs ${JSON.stringify(prefs)}`)
    }

    const locationsDoc = await databases.getDocument(
      config.db.id,
      config.db.collections.locations,
      userDoc.$id
    ).catch(() => null);
  
    if (!locationsDoc) {
      log(`Skipping locationsDoc ${locationsDoc.$id} - missing locations`);
      return null;
    } else {
      log(`locationsDoc ${JSON.stringify(locationsDoc)}`)
    }

    const audioQueries = [
      Query.orderAsc('$updatedAt'), 
      Query.equal("userId", userDoc.$id), 
      Query.equal('type', 'Audio'),
      Query.select(["$id", "type", "section", "fileId", "$createdAt", "$updatedAt"]),
      Query.limit(1)
    ];

    log(`audioQueries ${JSON.stringify(audioQueries)}`)
    const audios = await databases.listDocuments(config.db.id, config.db.collections.prompts, audioQueries).catch(() => null);
    const audiosDoc = audios.documents;

    const promptQueries = [
      Query.orderAsc('$updatedAt'), 
      Query.equal("userId", userDoc.$id), 
      Query.equal('type', 'Prompt'),
      Query.select(["$id", "type", "section", "promptQuestion", "promptAnswer", "$createdAt", "$updatedAt"]),
      Query.limit(5)
    ];

    log(`promptQueries ${JSON.stringify(audioQueries)}`)
    const prompts = await databases.listDocuments(config.db.id, config.db.collections.prompts, promptQueries).catch(() => null);
    const promptsDoc = prompts.documents;

    const imageQueries = [
      Query.orderAsc('$updatedAt'), 
      Query.equal("userId", userDoc.$id), 
      Query.equal('type', 'Image'),
      Query.select(["$id", "type", "fileId", "$createdAt", "$updatedAt"]),
      Query.limit(5)
    ];
  
    log(`imageQueries ${JSON.stringify(imageQueries)}`)
    const images = await databases.listDocuments(config.db.id, config.db.collections.prompts, imageQueries).catch(() => null);
    const imagesDoc = images.documents;

    // let combinedDocs = [
    //   ...audiosDoc,
    //   ...promptsDoc,
    //   ...imagesDoc
    // ];

    // combinedDocs = combinedDocs.sort((a, b) => new Date(b.$createdAt) - new Date(a.$createdAt));

    const goalsQueries = [
      Query.orderAsc('$updatedAt'), 
      Query.equal("userId", userDoc.$id), 
      Query.select(["$id", "title", "description", "type", "amount", "startDate", "endDate", "$createdAt", "$updatedAt"]),
      Query.limit(1), 
    ];

    log(`goalsQueries ${JSON.stringify(goalsQueries)}`)
    const goals = await databases.listDocuments(config.db.id, config.db.collections.goals, goalsQueries).catch(() => null);
    const goalsDoc = goals.documents;

    // Calculate age with validation
    let age;
    try {
      age = await this.calculateAge(userDoc.dateOfBirth);
      if (!age || age < 18) {
        log(`Invalid age for ${userDoc.$id}`);
        return null;
      }
    } catch (err) {
      log(`Invalid date_of_birth for ${userDoc.$id}: ${userDoc.dateOfBirth}`);
      return null;
    }

    userDoc.age = age;
    userDoc.audio = audiosDoc ?? [];
    userDoc.images = imagesDoc ?? [];
    userDoc.prompts = promptsDoc ?? [];
    userDoc.goals = goalsDoc ?? [];
    userDoc.location = locationsDoc ?? [];

    log(`userDoc ${JSON.stringify(userDoc)}`);

    // Generate embedding text
    const embeddingText = this.createEmbeddingText(userDoc, prefs);

    // Generate vector with retries
    const embedding = await retry(() => this.generateEmbeddings(embeddingText, log), { retries: 4, minDelay: 700 })

    return {
      id: userDoc.userId,
      values: embedding,
      metadata: {
        userId: userDoc.userId,
        bio: userDoc.bio,
        name: userDoc.name,
        email: userDoc.email,
        phone: userDoc.phone,
        gender: userDoc.gender || 'unspecified',
        age: userDoc.age,
        height: userDoc.height || null,
        occupation: userDoc.occupation || null,
        education: userDoc.education || null,
        ethnicity: userDoc.ethnicity || 'unspecified',
        religion: userDoc.religion || 'unspecified',
        drinking: userDoc.drinking || 'unspecified',
        smoking: userDoc.smoking || 'unspecified',
        fitnessLevel: userDoc.fitnessLevel || 'unspecified',
        relationshipIntention: userDoc.relationshipIntention || 'unspecified',
        politicalViews: userDoc.politicalViews || 'unspecified',
        communicationStyle: userDoc.communicationStyle.length > 0 ? userDoc.communicationStyle : ['Like texting regularly', 'Prefer phone/video calls', 'Like slow-paced conversations', 'Communicate in-depth'],
        dealBreakers: userDoc.dealBreakers.length > 0 ? userDoc.dealBreakers : ['Doesn\'t want kids', 'Smokes', 'Doesn\'t believe in monogamy', 'Political differences', 'Uninterested in personal growth'],
        importantValues: userDoc.importantValues.length > 0 ? userDoc.importantValues : ['Family-oriented', 'Career-driven', 'Faith-based', 'Emotionally available', 'Open communicator', 'Financially responsible', 'Community-focused'],
        interests: userDoc.interests.length > 0 ? userDoc.interests : [],
        
        address: userDoc.location.address,
        city: userDoc.location.city || 'unspecified',
        country: userDoc.location.country || 'unspecified',
        geoHash: userDoc.location.geoHash || 'unspecified',
        lat: userDoc.location.geoLocation[0] || 'unspecified',
        lng: userDoc.location.geoLocation[1] || 'unspecified',
        
        isUserVerified: userDoc.isUserVerified === true ? "true" : "false",
        goals: prefs.hideGoals ? undefined : JSON.stringify(userDoc.goals),
        images: userDoc.images.length > 0 ? JSON.stringify(userDoc.images) : JSON.stringify([]),
        audio: JSON.stringify(userDoc.audio) ?? JSON.stringify([]),
        prompts: userDoc.prompts.length > 0 ? JSON.stringify(userDoc.prompts) : JSON.stringify([]),
        hideGoals: prefs.hideGoals === true ? "true" : "false",
        pauseProfile: prefs.pauseProfile === true ? "true" : "false",
        onlyVerifiedMatch: prefs.onlyVerifiedMatch === true ? "true" : "false",
      }
    };
  }

  createEmbeddingText(user, prefs) {
    return `
      Profile: 
      Age: ${user.age}
      City: ${user.location.city || 'Not available'}
      Country: ${user.location.country || 'Not available'}
      Gender: ${user.gender}
      Height: ${user.height}
      Occupation: ${user.occupation || 'Not specified'}
      Education: ${user.education || 'Not specified'}
      Ethnicity: ${this.normalizeEthincity(user.ethnicity)}
      Religion: ${this.normalizeReligion(user.religion)}

      Drinking: ${user.drinking || (['Yes', 'Occasionally', 'No']).join(', ')}
      Smoking: ${user.smoking || (['Yes', 'Occasionally', 'No']).join(', ')}
      fitnessLevel: ${user.fitnessLevel || (['Very active', 'Moderately active', 'Not active']).join(', ')}
      relationshipIntention: ${user.relationshipIntention || (['Serious Relationship', 'Casual Dating', 'Friendship Only']).join(', ')}
      politicalViews: ${this.normalizePoliticalViews(user.politicalViews)}
      bio: ${user.bio || 'Not specified'}
      
      communicationStyle: ${(user.communicationStyle || ['Like texting regularly', 'Prefer phone/video calls', 'Like slow-paced conversations', 'Communicate in-depth']).join(', ')}
      dealBreakers: ${(user.dealBreakers || ['Doesn\'t want kids', 'Smokes', 'Doesn\'t believe in monogamy', 'Political differences', 'Uninterested in personal growth']).join(', ')}
      importantValues: ${(user.importantValues || ['Family-oriented', 'Career-driven', 'Faith-based', 'Emotionally available', 'Open communicator', 'Financially responsible', 'Community-focused']).join(', ')}
      Interests: ${(user.interests || []).join(', ')}

      Goals: ${JSON.stringify(user.goals)} 
      Audio: ${JSON.stringify(user.audio)}
      Images: ${JSON.stringify(user.images)}
      Prompts: ${JSON.stringify(user.prompts)}
    `;
  }

  /**
   * generateEmbeddings Helper
   */
  async generateEmbeddings(text, log) {
    try {
      const response = await this.openai.embeddings.create({
        model: config.models.embeddings, //'text-embedding-ada-002',
        input: text,
      });
  
      log(`Generated embedding (length: ${response.data[0].embedding.length})`);
      return response.data[0].embedding;
    } catch (err) {
      log(`Embedding error: ${err.message}`);
      throw err;
    }
  }

  /**
   * calculateAge Helper
   */
  async calculateAge(dob) {
    if (!dob) throw new Error('Missing date_of_birth');
    const birthDate = new Date(dob);
    if (isNaN(birthDate)) throw new Error('Invalid date format');
    
    const today = new Date();
    let age = today.getFullYear() - birthDate.getFullYear();
    const monthDiff = today.getMonth() - birthDate.getMonth();
    
    if (monthDiff < 0 || (monthDiff === 0 && today.getDate() < birthDate.getDate())) {
      age--;
    }
    
    return age >= 0 ? age : null;
  }

  // buildPineconeFilter(preferences, calculatedLoc, likedSwipe) {
  
  //   // minLat, maxLat, minLng, maxLng, crossesAntiMeridian

  //   return {
  //     pauseProfile: { $ne: "true" },
  //     ...(preferences.onlyVerifiedMatch ? { isUserVerified: { $eq: "true" } } : {}),
      
  //     gender: { $in: this.normalizeGenderPreference(preferences.genderPreference) },
  //     religion: { $in: this.normalizeReligionArr(preferences.religionPreference) },
  //     age: { $gte: preferences.ageRangePreference[0], $lte: preferences.ageRangePreference[1] },
  //     communicationStyle: { $in: this.normalizeCommunicationStyleArr(preferences.communicationStylePreference) },
  //     relationshipIntention: { $in: this.normalizeRelationshipIntentArr(preferences.relationshipIntentPreference) },
      
      
  //     drinking: { $eq: this.normalizeDrinkingSmokingArr(preferences.drinkingPreference) },
  //     smoking: { $eq: this.normalizeDrinkingSmokingArr(preferences.smokingPreference) },


  //     ethnicity: { $in: this.normalizeEthnicityArr(preferences.ethnicityPreference) },
  //     // // // DISTANCE HERE
  //     fitnessLevel: { $in: this.normalizeFitnessArr(preferences.fitnessLevelPreference) },
  //     height: { $gte: preferences.heightRangePreference[0], $lte: preferences.heightRangePreference[1] },
  //     politicalViews: { $in: this.normalizePoliticalViewsArr(preferences.politicalViewsPreference) }, 


  //     dealBreakers: { $in: this.normalizeDealBreakersArr(preferences.dealBreakersPreference) },
  //     importantValues: { $in: this.normalizeImportantValuesArr(preferences.importantValuesPreference) },      
  //     userId: { $nin: likedSwipe },
  //   };
  // }

  /**
   * Build a Pinecone metadata filter.
   *
   * @param preferences  // your Appwrite preference doc
   * @param calculatedLoc // { minLat, maxLat, minLng, maxLng, crossesAntiMeridian }
   * @param likedSwipe   // string[] of userIds to exclude
   */
  buildPineconeFilter(preferences, calculatedLoc, likedSwipe = []) {
    const clauses = [];

    // --- Base profile gates ---
    // Use booleans if your metadata is boolean; switch to "true"/"false" strings if you stored strings.
    clauses.push({ pauseProfile: { $ne: true } });
    if (preferences?.onlyVerifiedMatch) {
      clauses.push({ isUserVerified: { $eq: true } });
    }

    // --- Helper to add $in only when we have values ---
    const addIn = (field, arr) => {
      if (Array.isArray(arr) && arr.length) clauses.push({ [field]: { $in: arr } });
    };

    // --- Helper to add range ---
    const addRange = (field, min, max) => {
      const r = {};
      if (Number.isFinite(min)) r.$gte = min;
      if (Number.isFinite(max)) r.$lte = max;
      if (Object.keys(r).length) clauses.push({ [field]: r });
    };

    // --- Preferences ---
    addIn("gender", this.normalizeGenderPreference(preferences?.genderPreference));
    addIn("religion", this.normalizeReligionArr(preferences?.religionPreference));
    addRange(
      "age",
      preferences?.ageRangePreference?.[0],
      preferences?.ageRangePreference?.[1]
    );
    addIn(
      "communicationStyle",
      this.normalizeCommunicationStyleArr(preferences?.communicationStylePreference)
    );
    addIn(
      "relationshipIntention",
      this.normalizeRelationshipIntentArr(preferences?.relationshipIntentPreference)
    );

    // If your normalizeDrinkingSmokingArr returns ONE value, keep $eq.
    // If it returns an array of acceptable values, switch to $in.
    const drinking = this.normalizeDrinkingSmokingArr(preferences?.drinkingPreference);
    if (Array.isArray(drinking)) addIn("drinking", drinking);
    else if (drinking != null) clauses.push({ drinking: { $eq: drinking } });

    const smoking = this.normalizeDrinkingSmokingArr(preferences?.smokingPreference);
    if (Array.isArray(smoking)) addIn("smoking", smoking);
    else if (smoking != null) clauses.push({ smoking: { $eq: smoking } });

    addIn("ethnicity", this.normalizeEthnicityArr(preferences?.ethnicityPreference));
    addIn("fitnessLevel", this.normalizeFitnessArr(preferences?.fitnessLevelPreference));
    addRange(
      "height",
      preferences?.heightRangePreference?.[0],
      preferences?.heightRangePreference?.[1]
    );
    addIn(
      "politicalViews",
      this.normalizePoliticalViewsArr(preferences?.politicalViewsPreference)
    );
    addIn("dealBreakers", this.normalizeDealBreakersArr(preferences?.dealBreakersPreference));
    addIn(
      "importantValues",
      this.normalizeImportantValuesArr(preferences?.importantValuesPreference)
    );

    if (Array.isArray(likedSwipe) && likedSwipe.length) {
      clauses.push({ userId: { $nin: likedSwipe } });
    }

    // --- Distance (bounding box + antimeridian) ---
    if (calculatedLoc) {
      const { minLat, maxLat, minLng, maxLng, crossesAntiMeridian } = calculatedLoc;

      // latitude range
      clauses.push({ lat: { $gte: minLat, $lte: maxLat } });

      // longitude range (handle wrap-around)
      if (crossesAntiMeridian) {
        clauses.push({
          $or: [
            { lng: { $gte: minLng } }, // left segment (e.g., 170..180)
            { lng: { $lte: maxLng } }, // right segment (e.g., -180..-170)
          ],
        });
      } else {
        clauses.push({ lng: { $gte: minLng, $lte: maxLng } });
      }
    }

    // Final Pinecone filter
    return { $and: clauses };
  }


  normalizeRelationshipIntention(goal) {
    const defaults = ['Serious Relationship', 'Casual Dating', 'Friendship Only'];
    return (!goal || goal.includes("I'm not sure yet") || goal.includes("I prefer not to say") ? defaults.join(', ') : goal);
  }

  normalizeReligion(religion) {
    const defaults = ['Christianity', 'Islam', 'Judaism', 'Hinduism', 'Buddhism', 'Atheist', 'Agnostic', 'Astrology', 'Sikhism', 'Taoism / Daoism', 'Bahá\'í Faith', 'Confucianism', 'Zoroastrianism', 'Jainism', 'Pagan / Wicca', 'Rastafarianism', 'Unitarian Universalist', 'Scientology', 'Traditional African Religions', 'Spiritual but not Religious'];
    return ((!religion || religion.includes('Open to all') || religion.includes('I prefer not to say')) ? defaults.join(', ') : religion);
  }

  normalizeEthincity(ethnicity) {
    const defaults = ['All', 'White', 'Western Asians', 'African Americans', 'Asian', 'Native Hawaiian or other', 'Hispanic or Latino', 'Mixed ethnic group', 'Chinese'];
    return ((!ethnicity || ethnicity.includes('All') || ethnicity.includes('I prefer not to say')) ? defaults.join(', ') : ethnicity);
  }

  normalizePoliticalViews(politicalViews) {
    const defaults = ['Conservative', 'Liberal', 'Moderate', 'Apolitical'];
    return ((!politicalViews || politicalViews.includes('Open to all') || politicalViews.includes('Prefer to date someone with similar views')) ? defaults.join(', ') : politicalViews);
  }

  normalizeRelationshipIntentArr(type) {
    const defaults = ['Serious Relationship', 'Casual Dating', 'Friendship Only'];
    return ((!type || type.includes('Open to all')) ? defaults : type);
  }

  normalizeCommunicationStyleArr(type) {
    const defaults = ['Like texting regularly', 'Prefer phone/video calls', 'Like slow-paced conversations', 'Communicate in-depth'];
    return ((!type || type.includes('Open to all')) ? defaults : type);
  }

  normalizeDrinkingSmokingArr(type) {
    const defaults = ['Yes', 'Occasionally', 'No'];
    return ((!type || type.includes('Open to all')) ? defaults : type);
  }

  normalizeDealBreakersArr(type) {
    const defaults = ['Doesn\'t want kids', 'Smokes', 'Doesn\'t believe in monogamy', 'Political differences', 'Uninterested in personal growth'];
    return ((!type || type.includes('Open to all')) ? defaults : type);
  }

  normalizeImportantValuesArr(type) {
    const defaults = ['Family-oriented', 'Career-driven', 'Faith-based', 'Emotionally available', 'Open communicator', 'Financially responsible', 'Community-focused'];
    return ((!type || type.includes('Open to all')) ? defaults : type);
  }
  
  normalizeFitnessArr(type) {
    const defaults = ['Very active', 'Moderately active', 'Not active'];
    return ((!type || type.includes('Open to all')) ? defaults : type);
  }
  
  normalizePoliticalViewsArr(type) {
    // const defaults = ['Conservative', 'Liberal', 'Moderate', 'Apolitical', 'Open to all', 'Perfer to date someone with similar views'];
    const defaults = ['Conservative', 'Liberal', 'Moderate', 'Apolitical', 'Perfer to date someone with similar views'];
    return ((!type || type.includes('Open to all')) ? defaults : type);
  }

  normalizeGenderPreferenceArr(genderArr) {
    // map UI strings to metadata strings
    const mapToMeta = {
      Men:        'Male',
      Women:      'Female',
      'Non-binary': 'Non-binary',
    };
    const defaults = Object.values(mapToMeta); // ['Male','Female','Non-binary']
  
    // if no preference or “open”/“not say”, return all three
    if (
      !genderArr ||
      genderArr.includes('Open to all') ||
      genderArr.includes('Prefer not to say')
    ) {
      return defaults;
    }
  
    // otherwise map and filter out any unknown
    return genderArr
      .map(ui => mapToMeta[ui])
      .filter(v => v); // drop undefined
  }

  /**
   * @param {string | string[] | undefined | null} input
   * @returns {string[]}  // always an array of 'Male' | 'Female' | 'Non-binary'
   */
  normalizeGenderPreference(input) {
    if (!input) return DEFAULT_PREFS;

    // 1️⃣   normalise to an array of trimmed, lower-case tokens
    const tokens = (Array.isArray(input) ? input : input.split(/[,|]/))
      .map(t => t.trim().toLowerCase())
      .filter(Boolean);                     // drop empty pieces

    // 2️⃣   “open to all” or “prefer not to say” → everyone
    if (tokens.some(t => OPEN_OR_NONE.test(t))) return DEFAULT_PREFS;

    // 3️⃣   map UI → metadata, de-duplicate, and discard unknowns
    const result = [...new Set(tokens.map(t => UI_TO_META[t]).filter(Boolean))];

    // 4️⃣   if no valid token survived, fall back to the defaults
    return result.length ? result : DEFAULT_PREFS;
  }

  normalizeReligionArr(religion) {
    const defaults = ['Christianity', 'Islam', 'Judaism', 'Hinduism', 'Buddhism', 'Atheist', 'Agnostic', 'Astrology', 'Sikhism', 'Taoism / Daoism', 'Bahá\'í Faith', 'Confucianism', 'Zoroastrianism', 'Jainism', 'Pagan / Wicca', 'Rastafarianism', 'Unitarian Universalist', 'Scientology', 'Traditional African Religions', 'Spiritual but not Religious'];
    return ((!religion || religion.includes('Open to all') || religion.includes('I prefer not to say')) ? defaults : religion);
  }

  normalizeEthnicityArr(ethnicity) {
    const defaults = ['All', 'White', 'Western Asians', 'African Americans', 'Asian', 'Native Hawaiian or other', 'Hispanic or Latino', 'Mixed ethnic group', 'Chinese'];
    return ((!ethnicity || ethnicity.includes('Open to all')) ? defaults : ethnicity);
  }
} 