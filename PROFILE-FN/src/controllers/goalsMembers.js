import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { DocumentSanitizer } from '../utils/helpers/index.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleJoinGoalSchema, handleUpdateGoalSchema, handleDeleteGoalSchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';


export function makeGoalsMembersController(client, log, error) {
  const logger = createLogger();
  const db = new Databases(client);

  return {

    /** GET /api/v1/goals/members */
    async handleFetchGoalsMembers(req, res) {
      try {

          const currentUser = req.user;
          const limit = parseInt(req.query.limit) || 20;
          const goalId = req.query.goalId || null;
          const cursor = req.query.cursor || null;

          const queries = [
            Query.limit(limit),
            Query.orderDesc('$createdAt'),
            Query.equal("goalId", goalId)
          ];
      
          if (cursor) {
            queries.push(Query.cursorAfter(cursor));
          }

          const documents = await db.listDocuments(
            config.db.id,
            config.db.collections.goalsMembers,
            queries
          );

          const sanitizedDocs = DocumentSanitizer.sanitize(documents.documents, [
            '$id',
            'userId',
            'goalId',
            'fullName',
            'profileImg',
            'type',
            'dateJoined',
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
        logger.error(`handleFetchGoalsMembers`, err);
        error(`handleFetchGoalsMembers ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/goals/join */
    async handleJoinGoals(req, res) {
      const payload = req.bodyJson;
      const validated = handleJoinGoalSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      try {

        const { goalId, attendeeId } = validated.data;
        const currentUser = req.user;

        if (hasRequiredLabels(currentUser, userLabels)) {
          if (!attendeeId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          if (currentUser.$id !== attendeeId) {
            return res.json({ 
              statusCode: 403,
              statusMessage: "Forbidden",
              error: "You are not allowed"
            }, 403);
          }
        }
        
        const existingMembership = await db.listDocuments(
          config.db.id,
          config.db.collections.goalsMembers,
          [
            Query.equal("goalId", goalId),
            Query.equal("userId", attendeeId)
          ]
        );
        
        if (existingMembership.total > 0) {
          return res.json({ statusCode: 400, success: false, message: "User has already joined this goal."}, 400);
        }

        const goal = await db.getDocument(
          config.db.id,
          config.db.collections.goals,
          goalId
        )

        const attendee = await db.getDocument(
          config.db.id,
          config.db.collections.profiles,
          attendeeId
        )

        await db.createDocument(
          config.db.id,
          config.db.collections.goalsMembers,
          ID.unique(),
          { "goalId": goal.$id, "userId": attendeeId, "fullName": attendee.name, "profileImg": attendee.profileImg, "type": goal.type, "dateJoined": Math.floor(Date.now()/1000) },
        )

        const existingDoc = await db.listDocuments(
          config.db.id,
          config.db.collections.goalsMembers,
          [
            Query.select(["$id"]),
            Query.equal("goalId", goalId)
          ]
        );

        await db.updateDocument(
          config.db.id,
          config.db.collections.goals,
          goalId,
          {participantsCount: existingDoc?.total || 0},
        )

        return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleJoinGoals`, err);
        error(`handleJoinGoals ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },
  };
}