import { Databases, Account, ID, Query, Users, Permission, Role, MessagingProviderType } from 'node-appwrite';
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { DocumentSanitizer } from '../utils/helpers/index.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleCreateDevicesSchema, handleUpdateDevicesSchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';

export function makeDevicesController(client, log, error) {
  const logger = createLogger();
  const users = new Users(client);
  const db = new Databases(client);
  const accounts = new Account(client);

  return {

    /** GET /api/v1/device */
    async handleGetDevice(req, res) {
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
    
        let notifcationDoc = await this.getUserSettings(userId);
        const sanitizedDocs = DocumentSanitizer.sanitize([notifcationDoc], [
          '$id',
          'fcmTokens',
          'turnOnAllNotifications',
          'turnOffAllNotifications',
          'eventNotifications',
          'chatNotifications',
          'matchNotifications',
          'likesNotifications',
          'specialOfferNotifications',
          'appUpdateNotifications'
        ]);
    
        return res.json({ statusCode: 200, success: true, data: sanitizedDocs}, 200);
      } catch (err) {
        logger.error(`handleRegisterDevice`, err);
        error(`handleRegisterDevice ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** PATCH /api/v1/device */
    // async handleRegisterDevice(req, res) {
    //   const payload = req.bodyJson;
    //   const validated = handleCreateDevicesSchema.safeParse(payload);
    //   if (!validated.success) {
    //     return ErrorHelper.zod(validated.error, res);
    //   }
    
    //   try {
    //     const {
    //       userId, token, turnOnAllNotifications, turnOffAllNotifications, specialOfferNotifications, appUpdateNotifications,
    //       likesNotifications, matchNotifications, chatNotifications, eventNotifications,
    //       platform, deviceId, appVersion, previousToken
    //     } = validated.data;

    //     const currentUser = req.user;
    //     if (hasRequiredLabels(currentUser, userLabels)) {
    //       if (!userId) {
    //         return res.json({ 
    //           statusCode: 401,
    //           statusMessage: "Unauthorized",
    //           error: "Unauthorized user" 
    //         }, 401);
    //       }

    //       if (currentUser.$id !== userId) {
    //         return res.json({ 
    //           statusCode: 403,
    //           statusMessage: "Forbidden",
    //           error: "You are not allowed"
    //         }, 403);
    //       }
    //     }
    
    //     let doc = await this.getUserSettings(userId);
    
    //     // Helper: prepare notification settings
    //     let updateFields = {};
    //     if (turnOnAllNotifications === true) {
    //       updateFields = {
    //         turnOnAllNotifications: true,
    //         turnOffAllNotifications: false,
    //         eventNotifications: true,
    //         chatNotifications: true,
    //         matchNotifications: true,
    //         likesNotifications: true,
    //         specialOfferNotifications: true,
    //         appUpdateNotifications: true
    //       };
    //     } else if (turnOffAllNotifications === true) {
    //       updateFields = {
    //         turnOnAllNotifications: false,
    //         turnOffAllNotifications: true,
    //         eventNotifications: false,
    //         chatNotifications: false,
    //         matchNotifications: false,
    //         likesNotifications: false,
    //         specialOfferNotifications: false,
    //         appUpdateNotifications: false
    //       };
    //     } else {
    //       updateFields = {
    //         ...(turnOnAllNotifications !== undefined && { turnOnAllNotifications }),
    //         ...(turnOffAllNotifications !== undefined && { turnOffAllNotifications }),
    //         ...(eventNotifications !== undefined && { eventNotifications }),
    //         ...(chatNotifications !== undefined && { chatNotifications }),
    //         ...(matchNotifications !== undefined && { matchNotifications }),
    //         ...(likesNotifications !== undefined && { likesNotifications }),
    //         ...(specialOfferNotifications !== undefined && { specialOfferNotifications }),
    //         ...(appUpdateNotifications !== undefined && { appUpdateNotifications }),
    //       };
    //     }
    
    //     // Create new doc if missing
    //     if (!doc) {
    //       const data = {
    //         userId,
    //         ...updateFields,
    //         fcmTokens: [token],
    //         devicePlatforms: platform ? [platform] : [],
    //         deviceLastSeenAt: [DocumentSanitizer.now()],
    //         deviceAppVersions: appVersion ? [appVersion] : [],
    //       };
    
    //       doc = await db.createDocument(
    //         config.db.id,
    //         config.db.collections.notifications,
    //         ID.unique(),
    //         data
    //       );
    
    //       return res.json({ statusCode: 201, success: true }, 201);
    //     }
    
    //     // Existing doc: prepare device arrays
    //     const fcmTokens = Array.isArray(doc.fcmTokens) ? [...doc.fcmTokens] : [];
    //     const devicePlatforms = Array.isArray(doc.devicePlatforms) ? [...doc.devicePlatforms] : [];
    //     const deviceLastSeenAt = Array.isArray(doc.deviceLastSeenAt) ? [...doc.deviceLastSeenAt] : [];
    //     const deviceAppVersions = Array.isArray(doc.deviceAppVersions) ? [...doc.deviceAppVersions] : [];
    
    //     // Remove previous token if rotated
    //     if (previousToken && previousToken !== token) {
    //       const idx = fcmTokens.indexOf(previousToken);
    //       if (idx !== -1) {
    //         fcmTokens.splice(idx, 1);
    //         devicePlatforms.splice(idx, 1);
    //         deviceLastSeenAt.splice(idx, 1);
    //         deviceAppVersions.splice(idx, 1);
    //       }
    //     }
    
    //     // If token already exists, update metadata
    //     const i = fcmTokens.indexOf(token);
    //     if (i !== -1) {
    //       if (platform) devicePlatforms[i] = platform;
    //       deviceLastSeenAt[i] = DocumentSanitizer.now();
    //       if (appVersion) deviceAppVersions[i] = appVersion;
    
    //       await db.updateDocument(
    //         config.db.id,
    //         config.db.collections.notifications,
    //         doc.$id,
    //         { fcmTokens, devicePlatforms, deviceLastSeenAt, deviceAppVersions, ...updateFields }
    //       );
    
    //       return res.json({ statusCode: 200, success: true }, 200);
    //     }
    
    //     // New device token
    //     fcmTokens.push(token);
    //     devicePlatforms.push(platform || '');
    //     deviceLastSeenAt.push(DocumentSanitizer.now());
    //     deviceAppVersions.push(appVersion || '');
    
    //     await db.updateDocument(
    //       config.db.id,
    //       config.db.collections.notifications,
    //       doc.$id,
    //       { fcmTokens, devicePlatforms, deviceLastSeenAt, deviceAppVersions, ...updateFields }
    //     );
    
    //     return res.json({ statusCode: 200, success: true }, 200);
    //   } catch (err) {
    //     logger.error(`handleRegisterDevice`, err);
    //     error(`handleRegisterDevice ${JSON.stringify(err)}`);
    //     return ErrorHelper.handle(err, res);
    //   }
    // },

    /** POST /api/v1/devices */
    async handleRegisterDevice(req, res) {
      const payload = req.bodyJson;
      const validated = handleCreateDevicesSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }
    
      try {
        const {
          userId, token, turnOnAllNotifications, turnOffAllNotifications,
          specialOfferNotifications, appUpdateNotifications,
          likesNotifications, matchNotifications, chatNotifications, eventNotifications,
          platform, deviceId, deviceName, appVersion, previousToken
        } = validated.data;
    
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
    
        let doc = await this.getUserSettings(userId);
    
        // Prepare notification settings
        let updateFields = {};
        if (turnOnAllNotifications === true) {
          updateFields = {
            turnOnAllNotifications: true,
            turnOffAllNotifications: false,
            eventNotifications: true,
            chatNotifications: true,
            matchNotifications: true,
            likesNotifications: true,
            specialOfferNotifications: true,
            appUpdateNotifications: true
          };
        } else if (turnOffAllNotifications === true) {
          updateFields = {
            turnOnAllNotifications: false,
            turnOffAllNotifications: true,
            eventNotifications: false,
            chatNotifications: false,
            matchNotifications: false,
            likesNotifications: false,
            specialOfferNotifications: false,
            appUpdateNotifications: false
          };
        } else {
          updateFields = {
            ...(turnOnAllNotifications !== undefined && { turnOnAllNotifications }),
            ...(turnOffAllNotifications !== undefined && { turnOffAllNotifications }),
            ...(eventNotifications !== undefined && { eventNotifications }),
            ...(chatNotifications !== undefined && { chatNotifications }),
            ...(matchNotifications !== undefined && { matchNotifications }),
            ...(likesNotifications !== undefined && { likesNotifications }),
            ...(specialOfferNotifications !== undefined && { specialOfferNotifications }),
            ...(appUpdateNotifications !== undefined && { appUpdateNotifications }),
          };
        }
    
        // Prepare single-device arrays
        const now = DocumentSanitizer.now();
        const devicePlatform = platform || '';
        const deviceAppVersion = appVersion || '';
    
        const fcmTokens = [token];
        const devicePlatforms = [devicePlatform];
        const deviceLastSeenAt = [now];
        const deviceAppVersions = [deviceAppVersion];
    
        if (!doc) {
          // No document — create new one
          doc = await db.createDocument(
            config.db.id,
            config.db.collections.notifications,
            ID.unique(),
            {
              userId,
              ...updateFields,
              fcmTokens,
              devicePlatforms,
              deviceLastSeenAt,
              deviceAppVersions,
            }
          );
        } else {
          // Existing document — update with one token
          await db.updateDocument(
            config.db.id,
            config.db.collections.notifications,
            doc.$id,
            {
              fcmTokens,
              devicePlatforms,
              deviceLastSeenAt,
              deviceAppVersions,
              ...updateFields,
            }
          );
        }
    
        const existingTargets = await users.listTargets(
          userId,
          [Query.equal('providerType', MessagingProviderType.Push)]
        );
        
        log(`existingTargets: ${JSON.stringify(existingTargets)}`);
        
        const pushTarget = existingTargets.targets.find(
          (t) => t.identifier === token
        );
        
        log(`pushTarget: ${JSON.stringify(pushTarget)}`);
        
        if (pushTarget && pushTarget.$id) {
          log(`condition 1: updating existing target`);
          // createTarget(userId: string, targetId: string, providerType: MessagingProviderType, identifier: string, providerId?: string, name?: string): Promise<Models.Target>;
          await users.updateTarget(
            userId,
            pushTarget.$id,
            token,
            undefined,
            deviceName
          );

        } else {
          log(`condition 2: creating new target`);
          const targetId = ID.unique();
          log(`generated targetId: ${targetId}`);
          // updateTarget(userId: string, targetId: string, identifier?: string, providerId?: string, name?: string): Promise<Models.Target>;
          await users.createTarget(
            userId,
            targetId,
            MessagingProviderType.Push,
            token,
            undefined,
            deviceName
          );
        }
        
    
        return res.json({ statusCode: 200, success: true }, 200);
      } catch (err) {
        logger.error(`handleRegisterDevice`, err);
        error(`handleRegisterDevice ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },
    
    /** POST /api/v1/devices/unregister */
    async handleUnregisterDevice(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateDevicesSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      try {

        const { token, tokens } = validated.data;

        // normalize input
        let toRemove = [];
        if (Array.isArray(tokens) && tokens.length) {
          toRemove = tokens.filter(Boolean);
        } else if (typeof token === 'string' && token) {
          toRemove = [token];
        } else {
          return res.status(400).json({ error: 'token or tokens[] is required' });
        }

        let doc = await this.getUserSettings(userId);
        if (!doc) {
          // Nothing to remove; idempotent success
          // return res.status(200).json({ status: 'ok', removed: 0, remaining: 0 });
          return res.json({ statusCode: 200, success: true}, 200);
        }

        // Current arrays (keep them in sync)
        const fcmTokens = Array.isArray(doc.fcmTokens) ? [...doc.fcmTokens] : [];
        const devicePlatforms = Array.isArray(doc.devicePlatforms) ? [...doc.devicePlatforms] : [];
        const deviceLastSeenAt = Array.isArray(doc.deviceLastSeenAt) ? [...doc.deviceLastSeenAt] : [];
        const deviceAppVersions = Array.isArray(doc.deviceAppVersions) ? [...doc.deviceAppVersions] : [];

        if (!fcmTokens.length) {
          // return res.status(200).json({ status: 'ok', removed: 0, remaining: 0 });
          return res.json({ statusCode: 200, success: true}, 200);
        }

        const removeSet = new Set(toRemove);
        let removed = 0;
      
        // Build new arrays by keeping only indices whose token is NOT in removeSet
        const newTokens = [];
        const newPlatforms = [];
        const newLastSeen = [];
        const newAppVersions = [];

        for (let i = 0; i < fcmTokens.length; i++) {
          const t = fcmTokens[i];
          if (removeSet.has(t)) {
            removed++;
            continue; // drop this index in all arrays
          }
          newTokens.push(t);
          if (devicePlatforms.length) newPlatforms.push(devicePlatforms[i] ?? '');
          if (deviceLastSeenAt.length) newLastSeen.push(deviceLastSeenAt[i] ?? 0);
          if (deviceAppVersions.length) newAppVersions.push(deviceAppVersions[i] ?? '');
        }

        // If nothing changed, return idempotent OK
        if (removed === 0) {
          // return res.status(200).json({ status: 'ok', removed: 0, remaining: fcmTokens.length });
          return res.json({ statusCode: 200, success: true}, 200);
        }

        
        // return res.status(200).json({ status: 'ok', removed, remaining: newTokens.length });
        return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUnregisterDevice`, err);
        error(`handleUnregisterDevice ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    async getUserSettings(userId) {
      try {
        // settings doc is not guaranteed to have $id == userId; query by userId
        const queries = [
          Query.equal('userId', userId),
          Query.limit(1),
        ];

        const res = await db.listDocuments(
          config.db.id, 
          config.db.collections.notifications, 
          queries
        );

        return res.total ? (res.documents[0]) : null;
      } catch {
        return null;
      }
    }
  };
}