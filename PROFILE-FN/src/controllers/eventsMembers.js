import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { DocumentSanitizer } from '../utils/helpers/index.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleJoinEventSchema, handleUpdateGoalSchema, handleDeleteGoalSchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';


export function makeEventsMembersController(client, log, error) {
  const logger = createLogger();
  const db = new Databases(client);

  return {

    /** GET /api/v1/events/members */
    async handleFetchEventsMembers(req, res) {
      try {

        const currentUser = req.user;
        const limit = parseInt(req.query.limit) || 20;
        const eventId = req.query.eventId || null;
        const cursor = req.query.cursor || null;

        if(eventId === null) {
          return res.json({ 
            statusCode: 400,
            statusMessage: "bad_request",
            error: "EventId must be provided"
          }, 403);
        }

        const queries = [
          Query.limit(limit),
          Query.orderDesc('$createdAt'),
          Query.equal("eventId", eventId)
        ];

        if (cursor) {
          queries.push(Query.cursorAfter(cursor));
        }

        const documents = await db.listDocuments(
          config.db.id,
          config.db.collections.eventsMembers,
          queries
        );

        const sanitizedDocs = DocumentSanitizer.sanitize(documents.documents, [
          '$id',
          'userId',
          'eventId',
          'fullName',
          'profileImg',
          'eventTitle',
          'eventDate',
          'eventTime',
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
        logger.error(`handleFetchEventsMembers`, err);
        error(`handleFetchEventsMembers ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** GET /api/v1/events/calender */
    async handleCalenderEvents(req, res) {
      let filters = [];
      try {

        const currentUser = req.user;
        const { userId } = req.query || {};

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
          filters.push(Query.equal("userId", userId));
          filters.push(Query.select(["eventId", "eventTitle", "eventDate", "eventTime"]));
        }

        if(filters.length == 0) {
          return res.json({ error: "invalid query" }, 403);
        }
    
        const existingDoc = await db.listDocuments(
          config.db.id,
          config.db.collections.eventsMembers,
          filters.length ? filters : undefined
        );

        const sanitizedDocs = DocumentSanitizer.sanitize(existingDoc.documents, [
          '$id',
          'userId',
          'eventId',
          'fullName',
          'profileImg',
          'eventTitle',
          'eventDate',
          'eventTime',
          'dateJoined',
        ]);

        const docs = existingDoc.documents || [];
        const nextCursor = docs.length > 0 ? docs[docs.length - 1].$id : null;
    
        return res.json({ 
          statusCode: 200,
          success: true,
          documents: sanitizedDocs,
          total: existingDoc.total,
          nextCursor
        }, 200);
      } catch (err) {
        logger.error(`handleCalenderEvents`, err);
        error(`handleCalenderEvents ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/events/join */
    async handleJoinEvents(req, res) {
      const payload = req.bodyJson;
      const validated = handleJoinEventSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      try {

        const { eventId, attendeeId } = validated.data;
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
          config.db.collections.eventsMembers,
          [
            Query.equal("eventId", eventId),
            Query.equal("userId", attendeeId)
          ]
        );

        if (existingMembership.total > 0) {
          return res.json({ statusCode: 400, success: false, message: "User has already joined this events."}, 400);
        }

        const event = await db.getDocument(
          config.db.id,
          config.db.collections.events,
          eventId
        )

        const attendee = await db.getDocument(
          config.db.id,
          config.db.collections.profiles,
          attendeeId
        )

        await db.createDocument(
          config.db.id,
          config.db.collections.eventsMembers,
          ID.unique(),
          { "eventId": event.$id, "userId": attendeeId, "fullName": attendee.name, "profileImg": attendee.profileImg, "eventTitle": event.title, "eventDate": event.date, "eventTime": event.time, "dateJoined": Math.floor(Date.now()/1000) },
        )

        const existingDoc = await db.listDocuments(
          config.db.id,
          config.db.collections.eventsMembers,
          [
            Query.select(["$id"]),
            Query.equal("eventId", eventId)
          ]
        );

        await db.updateDocument(
          config.db.id,
          config.db.collections.events,
          eventId,
          {participantsCount: existingDoc?.total || 0},
        )

        return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleJoinEvents`, err);
        error(`handleJoinEvents ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },
  };
}