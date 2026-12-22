import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { z } from 'zod';
import { v4 as uuidv4 } from 'uuid';
import { OTPService } from '../services/otpService.js'
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { DocumentSanitizer, convertHeightToCm } from '../utils/helpers/index.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleUpdatePreferenceSchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';



export function makePreferenceController(client, log, error) {
  const logger = createLogger();
  const db = new Databases(client);

  return {

    /** GET /api/v1/preferences */
    async handleFetchPreferences(req, res) {
      const userId = req.query.userId || null;
      
      try {

        const currentUser = req.user;
        if (hasRequiredLabels(currentUser, userLabels)) {
          if (!userId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          if (currentUser.$id !== userId) {
            return res.json({ 
              statusCode: 403,
              statusMessage: "Forbidden",
              error: "You are not allowed"
            }, 403);
          }
        }

        if (!userId) {
          return res.json({ 
            statusCode: 400,
            statusMessage: "bad_request",
            error: "User id is required" 
          }, 400);
        }

        await db.getDocument(
          config.db.id,
          config.db.collections.profiles,
          userId
        )

        const prefsDoc = await db.getDocument(
          config.db.id,
          config.db.collections.preferences,
          userId
        )

        const sanitizedDocs = DocumentSanitizer.sanitize([prefsDoc], [
          '$id',
          'genderPreference',
          'religionPreference',
          'ageRangePreference',
          'communicationStylePreference',
          'relationshipIntentPreference',
          'drinkingPreference',
          'smokingPreference',
          'interestPreference',
          'ethnicityPreference',
          'maxDistancePreference',
          'fitnessLevelPreference',
          'heightRangePreference',
          'politicalViewsPreference',
          'dealBreakersPreference',
          'importantValuesPreference',
        ]);


        return res.json({ statusCode: 200, success: true, data: sanitizedDocs}, 200);
      } catch (err) {
        logger.error(`handleFetchPreferences`, err);
        error(`handleFetchPreferences ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** PATCH /api/v1/preferences */
    async handleUpdatePreferences(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdatePreferenceSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const {
        userId,
        genderPreference,
        religionPreference,
        ageRangePreference,
        communicationStylePreference,
        relationshipIntentPreference,
        drinkingPreference,
        smokingPreference,
        interestPreference,
        ethnicityPreference,
        maxDistancePreference,
        fitnessLevelPreference,
        heightRangePreference,
        politicalViewsPreference,
        dealBreakersPreference,
        importantValuesPreference
      } = validated.data;
      

      try {

        let heightRangeInCm;
        if (heightRangePreference && Array.isArray(heightRangePreference)) {
          try {
            heightRangeInCm = heightRangePreference.map(convertHeightToCm);
          } catch (err) {
            logger.error('Invalid height format', err);
            return res.status(400).json({ error: 'Invalid height format in height range.' });
          }
        }

        const preferencesToUpdate = Object.fromEntries(
          Object.entries({
            genderPreference,
            religionPreference,
            ageRangePreference,
            communicationStylePreference,
            relationshipIntentPreference,
            drinkingPreference,
            smokingPreference,
            interestPreference,
            ethnicityPreference,
            maxDistancePreference,
            fitnessLevelPreference,
            heightRangePreference: heightRangeInCm,
            politicalViewsPreference,
            dealBreakersPreference,
            importantValuesPreference
          }).filter(([_, value]) =>
            value !== undefined &&
            !(Array.isArray(value) && value.length === 0)
          )
        );

        const currentUser = req.user;
        if (hasRequiredLabels(currentUser, userLabels)) {
          if (!userId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          if (currentUser.$id !== userId) {
            return res.json({ 
              statusCode: 403,
              statusMessage: "Forbidden",
              error: "You are not allowed"
            }, 403);
          }
        }

        if (!userId) {
          return res.json({ 
            statusCode: 400,
            statusMessage: "bad_request",
            error: "User id is required" 
          }, 400);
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
          preferencesToUpdate,
        )

        return res.json({ statusCode: 200, success: true }, 200);
      } catch (err) {
        logger.error(`handleUpdatePreferences`, err);
        error(`handleUpdatePreferences ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    }
  };
}