import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { PineconeService } from '../services/pineconeService.js'
import { ErrorHelper } from '../utils/helpers/error.js';
import { LocationHelper } from '../utils/helpers/location.js';
import { createLogger } from '../utils/helpers/logger.js';
import { retry } from '../utils/helpers/retry.js';
import { config } from '../config/env.js';


export function makeInitController(client, log, error) {
  const logger = createLogger();
  const db = new Databases(client);
  const pineconeService = new PineconeService(client);

  return {

    /** GET / */
    async handleIndex(req, res) {
      if(req.body === "") {
        return res.json({ ok: true, ts: Date.now() });
      }

      
      const reqBody = req.bodyJson;
      let lastProcessedId = null;
  
      const metrics = {
        totalProcessed: 0,
        usersSkipped: 0,
        embeddingsGenerated: 0,
        pineconeUpdates: 0,
        errors: 0,
      };

      try {

        log(`reqBody ${JSON.stringify(reqBody)}`)

        let userDocId = null;
        if (reqBody.userId && reqBody.$id) {
          userDocId = reqBody.userId;
        } else if (reqBody.userId) {
          userDocId = reqBody.userId;
        } else if (reqBody.$id) {
          userDocId = reqBody.$id;
        }

        if(userDocId) {
          const user = await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            userDocId
          ).catch(() => null);
      
          if (!user) {
            log(`Skipping user ${userDocId} - missing user`);
            return res.json(`Skipping user ${userDocId} - missing user`, 200);
          }

          if(!user.isOnboardingCompleted) {
            log(`Skipping user ${userDocId} - isOnboardingCompleted ${user.isOnboardingCompleted}`);
            return res.json(`Skipping user ${userDocId} - isOnboardingCompleted ${user.isOnboardingCompleted}`, 200);
          }

          const prefs = await db.getDocument(
            config.db.id,
            config.db.collections.preferences,
            userDocId,
            [Query.select(["$id", "hideGoals", "pauseProfile", "onlyVerifiedMatch"])]
            // [Query.select(["$id", "geoHash", "hideGoals", "pauseProfile", "onlyVerifiedMatch"])]
          ).catch(() => null);
      
          if (!prefs) {
            log(`Skipping prefs ${userDocId} - missing prefs`);
            return res.json(`Skipping prefs ${userDocId} - missing prefs`, 200);
          }
          
          const locations = await db.getDocument(
            config.db.id,
            config.db.collections.locations,
            userDocId
          ).catch(() => null);
      
          if (!locations) {
            log(`Skipping locations ${userDocId} - missing locations`);
            return res.json(`Skipping locations ${userDocId} - missing locations`, 200);
          }

          const { geoHash, city, country, postalCode, address } = locations;
          const { hideGoals, pauseProfile, onlyVerifiedMatch } = prefs;
          const { $id, userId, type, name, email, phone, gender, dateOfBirth, height, 
              occupation, education, relationshipIntention, profileImg, bio, isUserVerified, 
              smoking, drinking, interests, fitnessLevel, politicalViews, ethnicity, 
              religion, communicationStyle, dealBreakers, importantValues, } = user;
      
          const updateFields = {
            ...($id !== undefined && { $id }),
            // ...(userId !== undefined && { userId }),
            ...(type !== undefined && { type }),
            ...(name !== undefined && { name }),
            ...(email !== undefined && { email }),
            ...(phone !== undefined && { phone }),
            ...(dateOfBirth !== undefined && { dateOfBirth }),
            ...(gender !== undefined && { gender }),
            ...(city !== undefined && { city }),
            ...(country !== undefined && { country }),
            ...(postalCode !== undefined && { postalCode }),
            ...(occupation !== undefined && { occupation }),
            ...(education !== undefined && { education }),
            ...(address !== undefined && { address }),
            ...(drinking !== undefined && { drinking }),
            ...(smoking !== undefined && { smoking }),
            ...(interests !== undefined && { interests }),
            ...(fitnessLevel !== undefined && { fitnessLevel }),
            ...(politicalViews !== undefined && { politicalViews }),
            ...(ethnicity !== undefined && { ethnicity }),
            ...(religion !== undefined && { religion }),
            ...(communicationStyle !== undefined && { communicationStyle }),
            ...(dealBreakers !== undefined && { dealBreakers }),
            ...(importantValues !== undefined && { importantValues }),
      
            ...(height !== undefined && { height }),
            ...(isUserVerified !== undefined && { isUserVerified }),
            ...(geoHash !== undefined && { geoHash }),
          
            ...(hideGoals !== undefined && { hideGoals }), 
            ...(pauseProfile !== undefined && { pauseProfile }),
            ...(onlyVerifiedMatch !== undefined && { onlyVerifiedMatch }),
          };

          updateFields.$id = updateFields.$id || updateFields.userId
          updateFields.userId = updateFields.userId || updateFields.$id 

          if (Object.values(updateFields).some(value => value === null || value === undefined)) {
            log(`Skipping user ${userDocId} - incomplete profile`);
            return res.json({ success: false, message: `Skipping user ${userDocId} - incomplete profile` }, 400);
          }

          const userList = [{$id, userId, type, name, email, phone, gender, dateOfBirth, height, 
            occupation, education, relationshipIntention, profileImg, bio, isUserVerified, 
            geoHash, city, country, postalCode, address, hideGoals, pauseProfile, onlyVerifiedMatch,
            smoking, drinking, interests, fitnessLevel, politicalViews, ethnicity, religion, communicationStyle, dealBreakers, importantValues}]

          const { vectors, errors } = await pineconeService.processUserChunk(db, userList, log, error);
          metrics.errors += errors;
          metrics.totalProcessed += userList.length - errors;

          // Batch upsert to Pinecone
          if (vectors.length > 0) {
            await retry(() => pineconeService.upserts(vectors), { retries: 4, minDelay: 700 })
            metrics.pineconeUpdates += vectors.length;
          }

          if (errors > 0) {
            log(`Chunk processed with ${errors} errors`);
          }
      
          return res.json({ success: true, metrics });
        }

        return res.json({ ok: true, ts: Date.now() });
      } catch (err) {
        logger.error(`handleFetchIndex`, err);
        error(`handleFetchIndex ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },


    /** GET /api/v1/explore */
    async handleExplore(req, res) {
      try {
        const userId = req.query.userId || null;

        if(userId === null) {
          return res.json({
            statusCode: 400,
            statusMessage: "bad request",
            message: "Invalid Query"
          }, 400);
        }

        const user = await db.getDocument(
          config.db.id,
          config.db.collections.profiles,
          userId
        )

        const prefs = await db.getDocument(
          config.db.id,
          config.db.collections.preferences,
          userId,
        )

        const location = await db.getDocument(
          config.db.id,
          config.db.collections.locations,
          userId
        )

        const queries = [
          Query.equal("swiperUserId", userId), 
          Query.equal("action", "Like"), 
          Query.select(['targetUserId'])
        ];

        const swipes = await db.listDocuments(
          config.db.id,
          config.db.collections.swipes, 
          queries
        );

        const swipesDoc = swipes.documents;
        let likedSwipe = []
        if (Array.isArray(swipesDoc) && swipesDoc.length > 0) {
          likedSwipe = swipesDoc.map(item => item.targetUserId);
        }
    
        likedSwipe.push(userId)

        log(`likedSwipelikedSwipe ${JSON.stringify(likedSwipe)}`)
        user.location = location;
        const queryText = pineconeService.createEmbeddingText(user, prefs);
        const embedding = await pineconeService.generateEmbeddings(queryText, log);
        log(`prefs ${JSON.stringify(prefs)}`)

        const calcuatedLoc = LocationHelper.bbox(location.geoLocation[0], location.geoLocation[1], prefs.maxDistancePreference)
        const filter = pineconeService.buildPineconeFilter(prefs, calcuatedLoc, likedSwipe);

        log(`filter ${JSON.stringify(filter)}`)
        const results = await pineconeService.query(embedding, filter);

        log(`results ${JSON.stringify(results)}`)
        
        return res.json({
          success: true,
          statusCode: 200,
          matches: results.matches.map(match => ({
            score: match.score,
            metadata: match.metadata
          }))
        });

      } catch (err) {
        logger.error(`handleExplore`, err);
        error(`handleExplore ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    }
  };
}