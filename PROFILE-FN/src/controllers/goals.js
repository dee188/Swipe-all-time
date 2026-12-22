import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { DocumentSanitizer } from '../utils/helpers/index.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleCreateGoalSchema, handleUpdateGoalSchema, handleDeleteGoalSchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';


export function makeGoalsController(client, log, error) {
  const logger = createLogger();
  const db = new Databases(client);

  return {

    /** GET /api/v1/goals/search */
    async handleSearchGoals(req, res) {
      try {

          const limit = parseInt(req.query.limit) || 20;
          const title = req.query.title || null;
          const cursor = req.query.cursor || null;

          const queries = [
            Query.limit(limit),
            Query.contains("title", title),
            Query.orderDesc('$createdAt')
          ];
      
          if (cursor) {
            queries.push(Query.cursorAfter(cursor));
          }

          const documents = await db.listDocuments(
            config.db.id,
            config.db.collections.goals,
            queries
          );

          const sanitizedDocs = DocumentSanitizer.sanitize(documents.documents, [
            '$id',
            'userId',
            'title',
            'description',
            'type',
            'amount',
            'startDate',
            'endDate',
            'isReminderEnabled',
            'reminderTime',
            'frequency',
            'participantsCount',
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
        logger.error(`handleFetchGoals`, err);
        error(`handleFetchGoals ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** GET /api/v1/goals */
    async handleFetchGoals(req, res) {
      try {

          const limit = parseInt(req.query.limit) || 20;
          const userId = req.query.userId || null;
          const cursor = req.query.cursor || null;

          const queries = [
            Query.limit(limit),
            Query.orderDesc('$createdAt')
          ];

          if (userId) {
            queries.push(Query.equal('userId', userId));
          }
      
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

          const user = await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            userId 
          )

          const documents = await db.listDocuments(
            config.db.id,
            config.db.collections.goals,
            queries
          );

          const sanitizedDocs = DocumentSanitizer.sanitize(documents.documents, [
            '$id',
            'userId',
            'title',
            'description',
            'type',
            'amount',
            'startDate',
            'endDate',
            'isReminderEnabled',
            'reminderTime',
            'frequency',
            'participantsCount',
          ]);

          const profileImg = user?.profileImg ?? null; // adjust key if your profile field name differs
          const docsWithProfile = sanitizedDocs.map((g) => ({
            ...g,
            profileImg,
          }));
      
          const docs = documents.documents || [];
          const nextCursor = docs.length > 0 ? docs[docs.length - 1].$id : null;
      
          return res.json({ 
            statusCode: 200,
            success: true,
            documents: docsWithProfile,
            total: documents.total,
            nextCursor
          }, 200);

      } catch (err) {
        logger.error(`handleFetchGoals`, err);
        error(`handleFetchGoals ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/goals */
    async handleCreateGoals(req, res) {
      const payload = req.bodyJson;
      const validated = handleCreateGoalSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      try {

        const { userId } = validated.data;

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

        await db.createDocument(
          config.db.id,
          config.db.collections.goals,
          ID.unique(),
          validated.data,
        )

        return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateBio`, err);
        error(`handleUpdateBio ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** GET /api/v1/goals/:id */
    async handleGetGoal(req, res) {
      try {
        const goalId = req.params.id?.trim();
        // 1️⃣ Validate goalId
        if (!goalId) {
          return res.json({
            statusCode: 400,
            statusMessage: "bad_request",
            error: "The 'id' parameter is required.",
          }, 400);
        }
    
        // 2️⃣ Fetch goal document
        let goal;
        try {
          goal = await db.getDocument(
            config.db.id,
            config.db.collections.goals,
            goalId
          );
        } catch (err) {
          // Appwrite throws an error if not found
          if (err?.code === 404) {
            return res.json(
              {
                statusCode: 404,
                statusMessage: "not_found",
                error: `Goal with id '${goalId}' not found.`,
              },
              404
            );
          }
          throw err; // rethrow other errors
        }
    
        // 3️⃣ Validate goal structure
        if (!goal || !goal.userId) {
          return res.json({
            statusCode: 500,
            statusMessage: "invalid_data",
            error: "Goal document missing required fields (userId).",
          }, 500);
        }
    
        // 4️⃣ Fetch user profile
        let user = null;
        try {
          user = await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            goal.userId
          );
        } catch (err) {
          if (err?.code !== 404) {
            logger.warn(`handleGetGoal: error fetching user for goal ${goalId}`, err);
          }
          // still proceed even if profile missing
        }
    
        // 5️⃣ Sanitize and enrich response
        const sanitizedDocs = DocumentSanitizer.sanitize([goal], [
          "$id",
          "userId",
          "title",
          "description",
          "type",
          "amount",
          "startDate",
          "endDate",
          "isReminderEnabled",
          "reminderTime",
          "frequency",
          "participantsCount",
        ]);
    
        const profileImg = user?.profileImg ?? null;
    
        const docsWithProfile = sanitizedDocs.map((g) => ({
          ...g,
          profileImg,
        }));
    
        // 6️⃣ Return response
        return res.json({ 
          statusCode: 200,
          success: true,
          goal: docsWithProfile, // fixed typo
        }, 200);
      } catch (err) {
        // 7️⃣ Centralized error handling
        logger.error("handleGetGoal failed:", err);
        error(`handleGetGoal ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },
    

    /** PATCH /api/v1/goals */
    async handleUpdateGoals(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateGoalSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      try {
        const { goalId, userId, title, description, type, startDate, endDate, isReminderEnabled, reminderTime, frequency } = validated.data;
        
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
          config.db.collections.goals,
          goalId
        )

        await db.updateDocument(
          config.db.id,
          config.db.collections.goals,
          goalId,
          {title, description, type, startDate, endDate, isReminderEnabled, reminderTime, frequency},
        )

          
        return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateGoals`, err);
        error(`handleUpdateGoals ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** DELETE /api/v1/goals */
    async handleDeleteGoals(req, res) {
      const payload = req.bodyJson;
      const validated = handleDeleteGoalSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      
      try {

        const { goalId, userId } = validated.data;
        const currentUser = req.user;
        
        if (goalId) {
          const prompt = await db.getDocument(
            config.db.id,
            config.db.collections.goals,
            goalId
          ).catch(() => null);
    
          if (!prompt) {
            return res.json({
              statusCode: 404,
              statusMessage: "not_found",
              error: "Goal not found" 
            }, 404);
          }        
    
          await db.deleteDocument(
            config.db.id,
            config.db.collections.goals,
            goalId
          );
    
          return res.json({
            statusCode: 200,
            success: true,
            deleted: 1
          }, 200);
        }

        if (userId) {
          // 🔒 Users can only delete their own goals
          if (hasRequiredLabels(currentUser, userLabels)) {
            if (currentUser.$id !== userId) {
              return res.json({
                statusCode: 403,
                statusMessage: "Forbidden",
                error: "Forbidden: Cannot delete goals for other users"
              }, 403);
            }
          }
    
          const result = await db.deleteDocuments(
            config.db.id,
            config.db.collections.goals,
            [Query.equal("userId", userId)]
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
          error: "Either goalId or userId must be provided"
        }, 400);

      } catch (err) {
        logger.error(`handleDeleteGoals`, err);
        error(`handleDeleteGoals ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    }
  };
}