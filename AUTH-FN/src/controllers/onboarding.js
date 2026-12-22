import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { OTPService } from '../services/otpService.js'
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { convertHeightToCm } from '../utils/helpers/index.js';
import { handleUpdateGenderSchema, handleUpdateGenderPreferenceSchema, 
  handleUpdateDobSchema, handleUpdateHoeSchema, handleUpdateReligion, handleUpdateInterestSchema, handleUpdateAgeRangeDistanceSchema,
  handleUpdateRelationshipIntentionSchema, handleUpdateSmokingSchema,
  handleUpdateBioSchema, handleUpdateEthnicitySchema, handleUpdateNameSchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';


// name, dob, height, occupation, education, gender, pictures
// gender_preference, religion, relationship_status, smoking, drinking relationship_goal, interests, love_language, communication_style, bio, prompts


export function makeOnboardingController(client, log, error) {
  const logger = createLogger();
  const users = new Users(client);
  const db = new Databases(client);
  const accounts = new Account(client);
  const otpService = new OTPService(client);

  return {
    /** POST /api/v1/onboarding/update-name */
    async handleUpdateName(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateNameSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, name } = validated.data;

      try {

          const currentUser = req.user;
          if(currentUser.$id !== userId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          if(currentUser.name !== "") {
            return res.json({ 
              statusCode: 409,
              statusMessage: "user_target_already_exists",
              error: "Name already exist" 
            }, 409);
          }

          await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            userId
          )

          await db.updateDocument(
            config.db.id,
            config.db.collections.profiles,
            userId,
            { "name": name },
          )

          await users.updateName(
            userId,
            name
          );

          return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateName`, err);
        error(`handleUpdateName ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/onboarding/update-dob */
    async handleUpdateDob(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateDobSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, dateOfBirth } = validated.data;

      try {

          const currentUser = req.user;
          if(currentUser.$id !== userId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          const user = await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            userId
          ).catch(() => null);

          await db.updateDocument(
            config.db.id,
            config.db.collections.profiles,
            userId,
            { "dateOfBirth": dateOfBirth },
          )

          return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateDob`, err);
        error(`handleUpdateDob ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/onboarding/update-hoe */
    async handleUpdateHOE(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateHoeSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, height, occupation, education } = validated.data;

      try {

          const currentUser = req.user;
          if(currentUser.$id !== userId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            userId
          ).catch(() => null);

          await db.updateDocument(
            config.db.id,
            config.db.collections.profiles,
            userId,
            { "education": education, "occupation": occupation, "height": convertHeightToCm(height) },
          )

          return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateHOE`, err);
        error(`handleUpdateHOE ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/onboarding/update-gender */
    async handleUpdateGender(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateGenderSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, gender, showGenderOnProfile } = validated.data;

      try {

          const currentUser = req.user;
          if(currentUser.$id !== userId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            userId
          )

          await db.updateDocument(
            config.db.id,
            config.db.collections.profiles,
            userId,
            { "gender": gender },
          )
          
          await db.updateDocument(
            config.db.id,
            config.db.collections.preferences,
            userId,
            { "showGenderOnProfile": showGenderOnProfile },
          )

          return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateGender`, err);
        error(`handleUpdateGender ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },
    
    /** POST /api/v1/onboarding/update-gender-preference */
    async handleUpdateGenderPreference(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateGenderPreferenceSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, genderPreference } = validated.data;

      try {

          const currentUser = req.user;
          if(currentUser.$id !== userId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            userId
          )

          await db.updateDocument(
            config.db.id,
            config.db.collections.preferences,
            userId,
            { "genderPreference": genderPreference },
          )

          return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateGenderPreference`, err);
        error(`handleUpdateGenderPreference ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/onboarding/update-religion */
    async handleUpdateReligion(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateReligion.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, religion } = validated.data;

      try {

          const currentUser = req.user;
          if(currentUser.$id !== userId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            userId
          )

          await db.updateDocument(
            config.db.id,
            config.db.collections.profiles,
            userId,
            { "religion": religion },
          )

          return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateReligion`, err);
        error(`handleUpdateReligion ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/onboarding/update-sd */
    async handleUpdateSmoking(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateSmokingSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, smoking, drinking } = validated.data;

      try {

          const currentUser = req.user;
          if(currentUser.$id !== userId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            userId
          )

          await db.updateDocument(
            config.db.id,
            config.db.collections.profiles,
            userId,
            { "smoking": smoking, "drinking": drinking },
          )

          await db.updateDocument(
            config.db.id,
            config.db.collections.preferences,
            userId,
            { "drinkingPreference": drinking, "smokingPreference": smoking },
          )

          return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateSmoking`, err);
        error(`handleUpdateSmoking ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/onboarding/update-relationship-intention */
    async handleUpdateRelationshipIntention(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateRelationshipIntentionSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, relationshipIntention } = validated.data;

      try {

          const currentUser = req.user;
          if(currentUser.$id !== userId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            userId
          )

          await db.updateDocument(
            config.db.id,
            config.db.collections.profiles,
            userId,
            { "relationshipIntention": relationshipIntention },
          )

          return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateRelationshipIntention`, err);
        error(`handleUpdateRelationshipIntention ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/onboarding/update-ethnicity */
    async handleUpdateEthnicity(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateEthnicitySchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, ethnicity } = validated.data;

      try {

          const currentUser = req.user;
          if(currentUser.$id !== userId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            userId
          )

          await db.updateDocument(
            config.db.id,
            config.db.collections.profiles,
            userId,
            { "ethnicity": ethnicity },
          )

          return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateEthnicity`, err);
        error(`handleUpdateEthnicity ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/onboarding/update-interest */
    async handleUpdateInterest(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateInterestSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, interests } = validated.data;

      try {

          const currentUser = req.user;
          if(currentUser.$id !== userId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            userId
          )

          await db.updateDocument(
            config.db.id,
            config.db.collections.profiles,
            userId,
            { "interests": interests },
          )

          return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateInterest`, err);
        error(`handleUpdateInterest ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/onboarding/update-ard */
    async handleUpdateAgeRangeDistance(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateAgeRangeDistanceSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, ageRange, maxDistance } = validated.data;

      try {

          const currentUser = req.user;
          if(currentUser.$id !== userId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            userId
          )

          await db.updateDocument(
            config.db.id,
            config.db.collections.preferences,
            userId,
            { "maxDistancePreference": maxDistance, "ageRangePreference": ageRange },
          )

          return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateAgeRangeDistance`, err);
        error(`handleUpdateAgeRangeDistance ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/onboarding/update-bio */
    async handleUpdateBio(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateBioSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, bio } = validated.data;

      try {

          const currentUser = req.user;
          if(currentUser.$id !== userId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            userId
          )

          await db.updateDocument(
            config.db.id,
            config.db.collections.profiles,
            userId,
            { "bio": bio, "isOnboardingCompleted": true },
          )

          return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateBio`, err);
        error(`handleUpdateBio ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },
  };
}