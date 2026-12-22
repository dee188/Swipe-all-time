import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { OTPService } from '../services/otpService.js'
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { DocumentSanitizer } from '../utils/helpers/index.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleCreateImagesSchema, handleUpdateImagesSchema, handleDeleteImagesSchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';

const MAX_IMAGES = 6;
export function makeImagesController(client, log, error) {
  const logger = createLogger();
  const db = new Databases(client);

  return {

    /** GET /api/v1/images */
    async handleFetchImages(req, res) {
      try {

          const limit = parseInt(req.query.limit) || 20;
          const userId = req.query.userId || null;
          const cursor = req.query.cursor || null;

          const queries = [
            Query.limit(limit),
            Query.orderDesc('$updatedAt'),
            Query.equal('type', 'Image')
          ];
      
          if (cursor) {
            queries.push(Query.cursorAfter(cursor));
          }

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

          if (userId) {
            queries.push(Query.equal("userId", userId));

            await db.getDocument(
              config.db.id,
              config.db.collections.profiles,
              userId
            )
          }

          const documents = await db.listDocuments(
            config.db.id,
            config.db.collections.prompts,
            queries
          );

          const documentsWithUrls = documents.documents.map(doc => {
            const fileId = doc.fileId;
        
            if (!fileId || typeof fileId !== 'string' || fileId.trim() === '') {
                return {
                    ...doc,
                    fileUrl: null
                };
            }
        
            const safeFileId = encodeURIComponent(fileId);
            const fileUrl = `${config.endpoint}/storage/buckets/${config.db.buckets.images}/files/${safeFileId}/preview?project=${config.projectId}&width=400&quality=80`;
        
            return {
                ...doc,
                fileUrl
            };
          });

          const sanitizedDocs = DocumentSanitizer.sanitize(documentsWithUrls, [
            '$id',
            'userId',
            'fileId',
            'fileUrl',
          ]);
      
          const docs = documents.documents || [];
          const nextCursor = docs.length > 0 ? docs[docs.length - 1].$id : null;
      
          return res.json({ 
            statusCode: 200,
            success: true,
            documents: sanitizedDocs,
            total: documents.total,
            nextCursor
          }, 200);

      } catch (err) {
        logger.error(`handleFetchPrompts`, err);
        error(`handleFetchPrompts ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/images */
    async handleCreateImages(req, res) {
      const payload = req.bodyJson;
      const validated = handleCreateImagesSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      try {

        const data = validated.data.map(prompt => ({
          ...prompt,
          type: "Image",
        }));

        const userId = data[0].userId;
        const allSameUser = data.every(prompt => prompt.userId === userId);
    
        if (!allSameUser) {
          return res.json({ 
            statusCode: 400,
            statusMessage: "bad_request",
            error: 'All images must belong to the same user' 
          }, 400);
        }

        const currentUser = req.user;
        if (hasRequiredLabels(currentUser, userLabels)) {
          if (currentUser.$id !== userId) {
            return res.json({ 
              statusCode: 403,
              statusMessage: "Forbidden",
              error: "You are not allowed to create images for this user"
            }, 403);
          }
        }

        const seen = new Set();
        const hasDuplicates = data.some(prompt => {
          const key = `${prompt.userId}:${prompt.fileId}`;
          if (seen.has(key)) return true;
          seen.add(key);
          return false;
        });
    
        if (hasDuplicates) {
          return res.json({
            statusCode: 400,
            statusMessage: "bad_request",
            error: "Duplicate fileId detected for the same user"
          }, 400);
        }

        await db.getDocument(
          config.db.id,
          config.db.collections.profiles,
          userId
        );

        const queries = [
          Query.orderDesc('$updatedAt'),
          Query.equal("userId", userId),
          Query.equal('type', 'Image')
        ];

        const docList = await db.listDocuments(
          config.db.id,
          config.db.collections.prompts,
          queries
        );

        const existingCount = docList.total;
        const incomingCount = data.length;

        if (incomingCount > MAX_IMAGES) {
          return res.json({
            statusCode: 400,
            statusMessage: 'bad_request',
            error: `Cannot upload more than ${MAX_IMAGES} images at once`,
          }, 400);
        }

        if (existingCount + incomingCount > MAX_IMAGES) {
          return res.json({
            statusCode: 400,
            statusMessage: 'bad_request',
            error: `Upload would exceed max of ${MAX_IMAGES} images (you already have ${existingCount})`,
          }, 400);
        }
    
        const docsToCreate = data.map(({ userId, fileId, type }) => ({
          $id: ID.unique(),
          userId,
          fileId,
          type,
        }));

        await db.createDocuments(
          config.db.id,
          config.db.collections.prompts,
          docsToCreate
        );

        return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleCreateImages`, err);
        error(`handleCreateImages ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** PATCH /api/v1/images */
    async handleUpdateImages(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateImagesSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      try {
        const currentUser = req.user;
        const imageIds = validated.data.map(p => p.imageId);

        const existingDocs = await db.listDocuments(
          config.db.id,
          config.db.collections.prompts,
          [
            Query.equal("$id", imageIds),
            Query.equal('type', 'Image')
          ]
        );    

        const authorizedUpdates = [];
        const skipped = [];

        for (const prompt of validated.data) {
          const found = existingDocs.documents.find(doc => doc.$id === prompt.imageId);
    
          if (!found) {
            skipped.push({ imageId: prompt.imageId, reason: "Not found" });
            continue;
          }
    
          if (found.userId !== currentUser.$id) {
            skipped.push({ imageId: prompt.imageId, reason: "Unauthorized" });
            continue;
          }
    
          authorizedUpdates.push({
            id: prompt.imageId,
            data: {
              fileId: prompt.fileId
            }
          });
        }

        const updatePromises = authorizedUpdates.map(({ id, data }) =>
          db.updateDocument(config.db.id, config.db.collections.prompts, id, data)
        );

        const updatedDocs = await Promise.all(updatePromises);
        return res.json({
          statusCode: 200,
          success: true,
          updated: updatedDocs.length,
          skipped
        }, 200);
      } catch (err) {
        logger.error(`handleUpdateImages`, err);
        error(`handleUpdateImages ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** DELETE /api/v1/images */
    async handleDeleteImages(req, res) {
      const payload = req.bodyJson;
      const validated = handleDeleteImagesSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      
      try {

        const { fileId, userId } = validated.data;
        const currentUser = req.user;
        
        if (fileId) {
          const prompt = await db.getDocument(
            config.db.id,
            config.db.collections.prompts,
            fileId
          );
    
          if (!prompt) {
            return res.json({
              statusCode: 404,
              statusMessage: "not_found",
              error: "Prompt not found" 
            }, 404);
          }
    
          if (hasRequiredLabels(currentUser, userLabels)) {          
            if (prompt && prompt.userId !== currentUser.$id) {
              return res.json({
                statusCode: 403,
                statusMessage: "Forbidden",
                error: "You do not own this prompt"
              }, 403);
            }
          }          
    
          await db.deleteDocument(
            config.db.id,
            config.db.collections.prompts,
            fileId
          );
    
          return res.json({
            statusCode: 200,
            success: true,
            deleted: 1
          }, 200);
        }

        if (userId) {
          // 🔒 Users can only delete their own prompts
          if (hasRequiredLabels(currentUser, userLabels)) {
            if (currentUser.$id !== userId) {
              return res.json({
                statusCode: 403,
                statusMessage: "Forbidden",
                error: "Forbidden: Cannot delete prompts for other users"
              }, 403);
            }
          }
    
          const result = await db.deleteDocuments(
            config.db.id,
            config.db.collections.prompts,
            [
              Query.equal("userId", userId),
              Query.equal('type', 'Image')
            ]
          );
    
          return res.json({
            statusCode: 200,
            success: true,
            deleted: result?.count ?? 0
          }, 200);
        }

        return res.json({
          statusCode: 400,
          statusMessage: "bad_request",
          error: "Either imageId or userId must be provided"
        }, 400);

      } catch (err) {
        logger.error(`handleDeleteImages`, err);
        error(`handleDeleteImages ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    }
  };
}