import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { z } from 'zod';
import { v4 as uuidv4 } from 'uuid';
import { OTPService } from '../services/otpService.js'
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { DocumentSanitizer } from '../utils/helpers/index.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleUpdatePreferenceSchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';



export function makeSettingsController(client, log, error) {
  const logger = createLogger();
  const db = new Databases(client);

  return {

    /** GET /api/v1/settings */
    async handleFetchSettings(req, res) {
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

        const userDoc = await db.getDocument(
          config.db.id,
          config.db.collections.profiles,
          userId
        )

        const prefsDoc = await db.getDocument(
          config.db.id,
          config.db.collections.preferences,
          userId
        )

        prefsDoc.isUserVerified = userDoc.isUserVerified
        prefsDoc.emailStatus = {
          email: userDoc.email,
          status: userDoc.isEmailVerified
        }
    
        prefsDoc.phoneStatus = {
          phone: userDoc.phone,
          status: userDoc.isPhoneVerified
        }

        const sanitizedDocs = DocumentSanitizer.sanitize([prefsDoc], [
          '$id',
          'isUserVerified',
          'phoneStatus',
          // 'emailStatus',
          'hideGoals',
          'pauseProfile',
          'onlyVerifiedMatch'
        ]);

        return res.json({ statusCode: 200, success: true, data: sanitizedDocs}, 200);
      } catch (err) {
        logger.error(`handleFetchSettings`, err);
        error(`handleFetchSettings ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** PATCH /api/v1/settings */
    async handleUpdateSettings(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdatePreferenceSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, hideGoals, pauseProfile, onlyVerifiedMatch } = validated.data;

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

        await db.getDocument(
          config.db.id,
          config.db.collections.profiles,
          userId
        )

        const updateFields = {
          ...(hideGoals !== undefined && { hideGoals }),
          ...(pauseProfile !== undefined && { pauseProfile }),
          ...(onlyVerifiedMatch !== undefined && { onlyVerifiedMatch })
        };

        await db.updateDocument(
          config.db.id,
          config.db.collections.preferences,
          userId,
          updateFields
        )

        return res.json({ statusCode: 200, success: true }, 200);
      } catch (err) {
        logger.error(`handleUpdateSettings`, err);
        error(`handleUpdateSettings ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    }
  };
}