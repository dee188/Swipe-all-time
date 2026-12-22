import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { OTPService } from '../services/otpService.js'
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { DocumentSanitizer } from '../utils/helpers/index.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleCreatePromptSchema, handleUpdatePromptSchema, handleDeletePromptSchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';


export function makePromptsController(client, log, error) {
  const logger = createLogger();
  const users = new Users(client);
  const db = new Databases(client);
  const accounts = new Account(client);
  const otpService = new OTPService(client);

  return {

    /** GET /api/v1/prompts */
    async handleFetchPrompts(req, res) {
      try {

          const limit = parseInt(req.query.limit) || 20;
          const userId = req.query.userId || null;
          const cursor = req.query.cursor || null;

          const queries = [
            Query.limit(limit),
            Query.orderDesc('$updatedAt'),
            Query.equal('type', 'Prompt')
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

          const sanitizedDocs = DocumentSanitizer.sanitize(documents.documents, [
            '$id',
            'userId',
            'section',
            'promptQuestion',
            'promptAnswer'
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

    /** POST /api/v1/prompts */
    async handleCreatePrompts(req, res) {
      const payload = req.bodyJson;
      const validated = handleCreatePromptSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      try {

        const data = validated.data.map(prompt => ({
          ...prompt,
          type: "Prompt",
        }));

        const userId = data[0].userId;
        const allSameUser = data.every(prompt => prompt.userId === userId);
    
        if (!allSameUser) {
          return res.json({ 
            statusCode: 400,
            statusMessage: "bad_request",
            error: 'All prompts must belong to the same user' 
          }, 400);
        }

        const currentUser = req.user;
        if (hasRequiredLabels(currentUser, userLabels)) {
          if (currentUser.$id !== userId) {
            return res.json({ 
              statusCode: 403,
              statusMessage: "Forbidden",
              error: "You are not allowed to create prompts for this user"
            }, 403);
          }
        }

        const seen = new Set();
        const hasDuplicates = data.some(prompt => {
          const key = `${prompt.userId}:${prompt.promptQuestion}`;
          if (seen.has(key)) return true;
          seen.add(key);
          return false;
        });
    
        if (hasDuplicates) {
          return res.json({
            statusCode: 400,
            statusMessage: "bad_request",
            error: "Duplicate promptQuestion detected for the same user"
          }, 400);
        }

        await db.getDocument(
          config.db.id,
          config.db.collections.profiles,
          userId
        );
    
        // Save prompts (upsert)
        const docsToCreate = data.map(({ type, userId, section, promptQuestion, promptAnswer }) => ({
          $id: ID.unique(),
          type,
          userId,
          section,
          promptQuestion,
          promptAnswer
        }));

        await db.createDocuments(
          config.db.id,
          config.db.collections.prompts,
          docsToCreate
        );

        return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateBio`, err);
        error(`handleUpdateBio ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** PATCH /api/v1/prompts */
    async handleUpdatePrompts(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdatePromptSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      try {
        const currentUser = req.user;
        const promptIds = validated.data.map(p => p.promptId);

        const existingDocs = await db.listDocuments(
          config.db.id,
          config.db.collections.prompts,
          [
            Query.equal("$id", promptIds),
            Query.equal('type', 'Prompt')
          ]
        );    

        const authorizedUpdates = [];
        const skipped = [];

        for (const prompt of validated.data) {
          const found = existingDocs.documents.find(doc => doc.$id === prompt.promptId);
    
          if (!found) {
            skipped.push({ promptId: prompt.promptId, reason: "Not found" });
            continue;
          }
    
          if (found.userId !== currentUser.$id) {
            skipped.push({ promptId: prompt.promptId, reason: "Unauthorized" });
            continue;
          }
    
          authorizedUpdates.push({
            id: prompt.promptId,
            data: {
              promptQuestion: prompt.promptQuestion,
              promptAnswer: prompt.promptAnswer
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
        logger.error(`handleUpdatePrompts`, err);
        error(`handleUpdatePrompts ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** DELETE /api/v1/prompts */
    async handleDeletePrompts(req, res) {
      const payload = req.bodyJson;
      const validated = handleDeletePromptSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      
      try {

        const { promptId, userId } = validated.data;
        const currentUser = req.user;
        
        if (promptId) {
          const prompt = await db.getDocument(
            config.db.id,
            config.db.collections.prompts,
            promptId
          );
    
          if (!prompt) {
            return res.json({
              statusCode: 404,
              statusMessage: "not_found",
              error: "Prompt not found" 
            }, 404);
          }
    
          if (hasRequiredLabels(currentUser, userLabels)) {
            if (currentUser.$id !== userId) {
              return res.json({
                statusCode: 403,
                statusMessage: "Forbidden",
                error: "You are not allowed to delete prompts for other users"
              }, 403);
            }
          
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
            promptId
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
              Query.equal('type', 'Prompt')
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
          error: "Either promptId or userId must be provided"
        }, 400);

      } catch (err) {
        logger.error(`handleDeletePrompts`, err);
        error(`handleDeletePrompts ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    }
  };
}