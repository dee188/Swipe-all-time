import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { DocumentSanitizer } from '../utils/helpers/index.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleCreateGoalSchema, handleUpdateGoalSchema, handleDeleteGoalSchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';


export function makeBlogsController(client, log, error) {
  const logger = createLogger();
  const db = new Databases(client);

  return {

    /** GET /api/v1/blogs */
    async handleFetchBlogs(req, res) {
      try {

          const limit = parseInt(req.query.limit) || 20;
          const cursor = req.query.cursor || null;

          const queries = [
            Query.limit(limit),
            Query.orderDesc('$createdAt')
          ];
      
          if (cursor) {
            queries.push(Query.cursorAfter(cursor));
          }

          const currentUser = req.user;
          if (hasRequiredLabels(currentUser, userLabels)) {
            if (!currentUser) {
              return res.json({ 
                statusCode: 401,
                statusMessage: "Unauthorized",
                error: "Unauthorized user" 
              }, 401);
            }
          }

          const existingDoc = await db.listDocuments(
            config.db.id,
            config.db.collections.selfHelp,
            queries
          );

          const docs = existingDoc.documents || [];
          const nextCursor = docs.length > 0 ? docs[docs.length - 1].$id : null;
          const uniqueUserIds = [...new Set(docs.map(event => event.authorId).filter(Boolean))];
  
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
  
          const enrichedEvents = docs.map(event => {
            const sanitized = DocumentSanitizer.sanitize([event], [
              'title', 'authorId', 'published', 'publishedAt', 'tags', 'contentType', 'content', 'imageIds', 'audioFile', 'videoFile', '$updatedAt'
            ])[0];
          
            // Generate preview URLs for imageIds
            let imageUrls = [];
            if (Array.isArray(sanitized.imageIds) && sanitized.imageIds.length > 0) {
              imageUrls = sanitized.imageIds
                .filter(id => typeof id === 'string' && id.trim() !== '')
                .map(imageId => {
                  const safeId = encodeURIComponent(imageId);
                  return `${config.endpoint}/storage/buckets/${config.db.buckets.blogs}/files/${safeId}/preview?project=${config.projectId}&width=400&quality=80`;
                });
            }
          
            return {
              ...sanitized,
              imageUrls, // Array of generated image preview URLs
              author: usersMap[event.authorId] || null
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
        logger.error(`handleFetchBlogs`, err);
        error(`handleFetchBlogs ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },
  };
}