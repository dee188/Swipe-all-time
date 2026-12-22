import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleUpdateLogsSchema } from '../utils/helpers/validation.js';
import { DocumentSanitizer } from '../utils/helpers/index.js';
import { config } from '../config/env.js';

export function makeNotificationController(client, log, error) {
  const logger = createLogger();
  const users = new Users(client);
  const db = new Databases(client);

  return {

    /** GET /api/v1/logs */
    async handleFetchLogs(req, res) {
      let filters = [];

      try {
        const { userId, cursor, limit } = req.query || {};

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

        const limitParam = parseInt(limit) || 20;
        filters.push(Query.limit(limitParam))

        if (cursor) {
          filters.push(Query.cursorAfter(cursor));
        }

        if (userId) {
          filters.push(Query.equal("userId", userId));
        }

        const existingDoc = await db.listDocuments(
          config.db.id,
          config.db.collections.logs,
          filters.length ? filters : undefined
        );

        const docs = existingDoc.documents || [];
        const nextCursor = docs.length > 0 ? docs[docs.length - 1].$id : null;
        const uniqueUserIds = [...new Set(docs.map(user => user.senderId).filter(Boolean))];

        log(`docs ${JSON.stringify(docs)}`)
        log(`uniqueUserIds ${JSON.stringify(uniqueUserIds)}`)

        let usersMap = {};
        if (uniqueUserIds.length > 0) {
          const userDocs = await db.listDocuments(
            config.db.id,
            config.db.collections.profiles,
            [Query.equal('$id', uniqueUserIds)],
          );

          const userDocuments = userDocs?.documents || [];
          const sanitizedUsers = DocumentSanitizer.sanitize(userDocuments, ['$id', 'name', 'profileImg']);
          usersMap = sanitizedUsers.reduce((acc, user) => {
            acc[user.$id] = user;
            return acc;
          }, {});
        }

        const enrichedEvents = docs.map(user => {
          const sanitized = DocumentSanitizer.sanitize([user], [
            '$id',
            'userId',
            'type',
            'message',
            'status',
            'timestamp',
          ])[0];
          
    
          return {
            ...sanitized,
            user: usersMap[user.senderId] || null
          };
        });
    
        return res.json({
          statusCode: 200,
          success: true,
          documents: enrichedEvents,
          total: existingDoc.total,
          nextCursor
        }, 200);

      } catch (err) {
        logger.error(`handleFetchEvents`, err);
        error(`handleFetchEvents ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** PATCH /api/v1/logs */
    async handleUpdateLogs(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateLogsSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      try {

        const { userId, notificationId } = validated.data;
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

        await db.getDocument(
          config.db.id,
          config.db.collections.logs,
          notificationId,
        )

        await db.updateDocument(
          config.db.id,
          config.db.collections.logs,
          notificationId,
          {status: 'read'}
        )
          
        return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateLogs`, err);
        error(`handleUpdateLogs ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },
  };
}