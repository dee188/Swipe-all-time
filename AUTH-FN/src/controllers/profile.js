import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { z } from 'zod';
import { v4 as uuidv4 } from 'uuid';
import { OTPService } from '../services/otpService.js'
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { DocumentSanitizer } from '../utils/helpers/index.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleChangePasswordSchema, handleDeleteAccountSchema, 
  handleUpdateProfileSchema, handleUpdateBioSchema, updateLocationSchema,
 } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';



export function makeProfileController(client, log, error) {
  const logger = createLogger();
  const users = new Users(client);
  const db = new Databases(client);
  const accounts = new Account(client);
  const otpService = new OTPService(client);

  return {

    /** PATCH /api/v1/profile/bio */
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
            { "bio": bio },
          )

          return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateBio`, err);
        error(`handleUpdateBio ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** PATCH /api/v1/profile/location */
    async handleUpdateLocation(req, res) {
      const payload = req.bodyJson;
      const validated = updateLocationSchema.strip().safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, geoLocation, address, postalCode, city, country } = validated.data;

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

        const existingLoc = await db.getDocument(
          config.db.id,
          config.db.collections.locations,
          userId
        ).catch(() => null);

        if(existingLoc === null) {
          await db.createDocument(
            config.db.id,
            config.db.collections.locations,
            userId,
            { "userId": userId, "geoLocation": geoLocation, "address": address, "postalCode": postalCode, "city": city, "country": country },
            [ 
              Permission.read(Role.user([userId])),
              Permission.write(Role.user([userId])),
              Permission.delete(Role.user([userId])),
      
              Permission.read(Role.team('Admin')),
              Permission.write(Role.team('Admin')),
              Permission.delete(Role.team('Admin')),
            ], 
          )
        } else {
          await db.updateDocument(
            config.db.id,
            config.db.collections.locations,
            userId,
            { "geoLocation": geoLocation, "address": address, "postalCode": postalCode, "city": city, "country": country },
          )
        }
        
        return res.json({ statusCode: 200, success: true }, 200);
      } catch (err) {
        logger.error(`handleUpdateLocation`, err);
        error(`handleUpdateLocation ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** GET /api/v1/profile */
    async handleGetProfile(req, res) {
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

        const userDoc = await db.getDocument(
          config.db.id,
          config.db.collections.profiles,
          userId
        )

        const sanitizedDocs = DocumentSanitizer.sanitize([userDoc], [
          '$id',
          'religion', 
          'drinking', 
          'smoking', 
          'communicationStyle', 
          'relationshipIntention', 
          'interests', 
          'fitnessLevel', 
          'dealBreakers',
          'politicalViews', 
          'importantValues'  
        ]);

        return res.json({ statusCode: 200, success: true, data: sanitizedDocs}, 200);
      } catch (err) {
        logger.error(`handleGetProfile`, err);
        error(`handleGetProfile ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** PATCH /api/v1/profile */
    async handleUpdateProfile(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateProfileSchema.strip().safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { 
        userId, 
        religion, 
        drinking, 
        smoking, 
        communicationStyle, 
        relationshipIntention, 
        interests, 
        fitnessLevel, 
        dealBreakers,
        politicalViews, 
        importantValues  
      } = validated.data;

      try {

        const profileToUpdate = Object.fromEntries(
          Object.entries({
            religion, 
            drinking, 
            smoking, 
            communicationStyle, 
            relationshipIntention, 
            interests, 
            fitnessLevel, 
            dealBreakers,
            politicalViews, 
            importantValues
          }).filter(([_, value]) =>
            value !== undefined &&
            !(Array.isArray(value) && value.length === 0)
          )
        );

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
          profileToUpdate
        )
        
        return res.json({ statusCode: 200, success: true }, 200);
      } catch (err) {
        logger.error(`handleUpdateProfile`, err);
        error(`handleUpdateProfile ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/profile/change-password */
    async handleChangePassword(req, res) {
      const payload = req.bodyJson;
      const validated = handleChangePasswordSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, password, confirmPassword } = validated.data;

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

          await users.updatePassword(
            userId,
            password
          );

          return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUserLogin`, err);
        error(`handleUserLogin ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/profile/delete-accunt */
    async handleDeleteAccount(req, res) {
      const payload = req.bodyJson;
      const validated = handleDeleteAccountSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId, email, reason } = validated.data;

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

          if(user?.email !== email) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          await db.updateDocument(
            config.db.id,
            config.db.collections.profiles,
            userId,
            { "reason": reason, "accountDeletionRequest": true },
          )

          return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUserLogin`, err);
        error(`handleUserLogin ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },
  };
}