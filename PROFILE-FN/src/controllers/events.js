import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { StripeService } from '../services/stripeService.js'
import { DocumentSanitizer } from '../utils/helpers/index.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleCreateEventSchema, handleUpdateEventSchema, handleDeleteEventSchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';


export function makeEventsController(client, log, error) {
  const logger = createLogger();
  const db = new Databases(client);
  const stripeService = new StripeService(client);

  return {

    /** GET /api/v1/events/search */
    async handleSearchEvents(req, res) {
      let filters = [];

      try {
        const { type, userId, dueDate, upcoming, country, city, limit, lat, lon, radius = 10 } = req.query || {};

        // Handle current date for due_date and upcoming filters
        const currentDate = new Date();
        const currentISODate = currentDate.toISOString().split("T")[0];
        const limitParam = parseInt(limit) || 20;
        const cursor = req.query.cursor || null;

        queries.push(Query.cursorAfter(cursor));

        if (lat && lon) {
          const userLat = parseFloat(lat);
          const userLng = parseFloat(lon);
          const searchRadius = parseFloat(radius);


        }

        if (userId) {
          filters.push(Query.equal("userId", userId));
        }

        if (country) {
          filters.push(Query.equal("country", country));
        }
    
        if (city) {
          filters.push(Query.equal("city", city));
        }
    
        if (type) {
          filters.push(Query.equal("type", type));
        }

        if (dueDate === "true") {
          filters.push(Query.lessThan("date", currentISODate)); 
        }
    
        if (upcoming === "true") {
          filters.push(Query.greaterThanEqual("date", currentISODate));
        }

        if (cursor) {
          filters.push(Query.cursorAfter(cursor));
        }

        const existingDoc = await db.listDocuments(
          config.db.id,
          config.db.collections.events,
          filters.length ? filters : undefined,
          limitParam
        );

        const docs = existingDoc.documents || [];
        const nextCursor = docs.length > 0 ? docs[docs.length - 1].$id : null;
        const uniqueUserIds = [...new Set(docs.map(event => event.userId).filter(Boolean))];

        let usersMap = {};
        if (uniqueUserIds.length > 0) {
          const userDocs = await db.listDocuments(
            config.db.id,
            config.db.collections.profiles,
            [Query.equal('$id', uniqueUserIds)],
            limitParam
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
            '$id',
            'userId',
            'title',
            'description',
            'image',
            'type',
            'amount',
            'currency',
            'geoLocation',
            'address',
            'city',
            'country',
            'postalCode',
            'date',
            'time',
            'duration',
            'maxParticipant',
            'requiredItems',
            'participantsCount',
          ])[0];
          
    
          return {
            ...sanitized,
            user: usersMap[event.userId] || null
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

    /** GET /api/v1/events */
    async handleFetchEvents(req, res) {
      let filters = [];

      try {
        const { dueDate, upcoming, country, city, limit } = req.query || {};

        // Handle current date for due_date and upcoming filters
        const currentDate = new Date();
        const currentISODate = currentDate.toISOString().split("T")[0];
        const limitParam = parseInt(limit) || 20;
        const cursor = req.query.cursor || null;

        filters.push(Query.limit(limitParam))

        if (country) {
          filters.push(Query.equal("country", country));
        }
    
        if (city) {
          filters.push(Query.equal("city", city));
        }

        if (dueDate === "true") {
          filters.push(Query.lessThan("date", currentISODate)); 
        }
    
        if (upcoming === "true") {
          filters.push(Query.greaterThanEqual("date", currentISODate));
        }

        if (cursor) {
          filters.push(Query.cursorAfter(cursor));
        }

        const existingDoc = await db.listDocuments(
          config.db.id,
          config.db.collections.events,
          filters.length ? filters : undefined
        );

        const docs = existingDoc.documents || [];
        const nextCursor = docs.length > 0 ? docs[docs.length - 1].$id : null;
        const uniqueUserIds = [...new Set(docs.map(event => event.userId).filter(Boolean))];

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
            '$id',
            'userId',
            'title',
            'description',
            'image',
            'type',
            'amount',
            'currency',
            'geoLocation',
            'address',
            'city',
            'country',
            'postalCode',
            'date',
            'time',
            'duration',
            'maxParticipant',
            'requiredItems',
            'participantsCount',
          ])[0];
          
    
          return {
            ...sanitized,
            user: usersMap[event.userId] || null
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

    /** POST /api/v1/events */
    async handleCreateEvents(req, res) {
      const payload = req.bodyJson;
      const validated = handleCreateEventSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      try {

        const { amount, currency, userId, title, description, address, 
          geoLocation, city, country, postalCode, date, time, 
          duration, maxParticipant, type, requiredItems, image } = validated.data;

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

          const now = new Date();
          const eventDateTime = new Date(`${date}T${time || '00:00'}:00Z`); 
          if (eventDateTime < now) {
            throw ErrorHelper.badRequest("Event date and time cannot be in the past.");
          }
          
          await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            userId
          )

          const fileUrl =
          typeof image === 'string' && image
            ? `${config.endpoint}/storage/buckets/${config.db.buckets.events}/files/${image}/preview?project=${config.projectId}&width=400&quality=80`
            : undefined;

          const updateFields = {
            ...(userId !== undefined && { userId }),
            ...(amount !== undefined && { amount }),
            ...(currency !== undefined && { currency }),
            ...(title !== undefined && { title }),
            ...(geoLocation !== undefined && { geoLocation }),
            ...(city !== undefined && { city }),
            ...(country !== undefined && { country }),
            ...(postalCode !== undefined && { postalCode }),
            ...(description !== undefined && { description }),
            ...(address !== undefined && { address }),
            ...(date !== undefined && { date }),
            ...(time !== undefined && { time }),
            ...(duration !== undefined && { duration }),
            ...(maxParticipant !== undefined && { maxParticipant }),
            ...(type !== undefined && { type }),
            ...(requiredItems !== undefined && { requiredItems }),
            ...(fileUrl !== undefined && { image: fileUrl }),
          };

          const existingDoc = await db.listDocuments(
            config.db.id,
            config.db.collections.eventCountries,
            [
              Query.equal("city", city),
              Query.equal("country", country),
              Query.limit(1)
            ]
          );

          if(existingDoc.documents.length == 0) {
            await db.createDocument(
              config.db.id,
              config.db.collections.eventCountries,
              ID.unique(),
              {city, country}
            )
          }

          // const geohashLength = getOptimalGeohashLength(5); // 5km
          // const baseGeoHash = encodeBase32(event_geo_location[0], event_geo_location[1], geohashLength); // userLat, userLng
          // updateFields.geo_hash = baseGeoHash;

          // const { productId, priceId } = await stripeService.createStripeProduct({ title, description, amount, currency });
          // updateFields.priceId = priceId;
          // updateFields.productId = productId;

          await db.createDocument(
            config.db.id,
            config.db.collections.events,
            ID.unique(),
            updateFields
          )

          return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateBio`, err);
        error(`handleUpdateBio ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** PATCH /api/v1/events */
    async handleUpdateEvents(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateEventSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      try {

        const { amount, currency, userId, eventId, title, description, address, 
          geoLocation, city, country, postalCode, date, time, 
          duration, maxParticipant, type, requiredItems, image } = validated.data;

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

          const now = new Date();
          const eventDateTime = new Date(`${date}T${time || '00:00'}:00Z`); 
          if (eventDateTime < now) {
            throw ErrorHelper.badRequest("Event date and time cannot be in the past.");
          }
          
          await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            userId
          )

          const eventDoc = await db.getDocument(
            config.db.id,
            config.db.collections.events,
            eventId,
          )

          const fileUrl =
          typeof image === 'string' && image
            ? `${config.endpoint}/storage/buckets/${config.db.buckets.events}/files/${image}/preview?project=${config.projectId}&width=400&quality=80`
            : undefined;

          const updateFields = {
            ...(amount !== undefined && { amount }),
            ...(currency !== undefined && { currency }),
            ...(title !== undefined && { title }),
            ...(geoLocation !== undefined && { geoLocation }),
            ...(city !== undefined && { city }),
            ...(country !== undefined && { country }),
            ...(postalCode !== undefined && { postalCode }),
            ...(description !== undefined && { description }),
            ...(address !== undefined && { address }),
            ...(date !== undefined && { date }),
            ...(time !== undefined && { time }),
            ...(duration !== undefined && { duration }),
            ...(maxParticipant !== undefined && { maxParticipant }),
            ...(type !== undefined && { type }),
            ...(requiredItems !== undefined && { requiredItems }),
            ...(image !== undefined && { image: fileUrl }),
          };

          if(eventDoc.city != city || eventDoc.country != country) {
            const existingDoc = await db.listDocuments(
              config.db.id,
              config.db.collections.eventCountries,
              [
                Query.equal("city", city),
                Query.equal("country", country),
                Query.limit(1)
              ]
            );
  
            if(existingDoc.documents.length == 0) {
              await db.createDocument(
                config.db.id,
                config.db.collections.eventCountries,
                ID.unique(),
                {city, country}
              )
            }

            // const geohashLength = getOptimalGeohashLength(5); // 5km
            // const baseGeoHash = encodeBase32(event_geo_location[0], event_geo_location[1], geohashLength); // userLat, userLng
            // updateFields.geo_hash = baseGeoHash;
          }

          // if (eventDoc.productId) {
          //   await stripeService.updateStripeProduct({
          //     productId: eventDoc.productId,
          //     title,
          //     description,
          //   });

          //   const hasPriceChanged = (
          //     (amount !== undefined && amount !== eventDoc.amount) ||
          //     (currency !== undefined && currency !== eventDoc.currency)
          //   );

          //   if (hasPriceChanged) {
          //     await stripeService.deactivatePrice({
          //       oldPriceId: eventDoc.priceId
          //     });

          //     newPriceId = await stripeService.createNewPrice({
          //       productId: eventDoc.productId,
          //       amount,
          //       currency,
          //     });
          
          //     updateFields.priceId = newPriceId;
          //   }
          // }

          await db.updateDocument(
            config.db.id,
            config.db.collections.events,
            eventId,
            updateFields,
          )
          
        return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateEvents`, err);
        error(`handleUpdateEvents ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** DELETE /api/v1/events */
    async handleDeleteEvents(req, res) {
      const payload = req.bodyJson;
      const validated = handleDeleteEventSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      
      try {

        const { eventId, userId } = validated.data;
        const currentUser = req.user;
        
        if (eventId) {
          await db.getDocument(
            config.db.id,
            config.db.collections.events,
            eventId
          )     
    
          await db.deleteDocument(
            config.db.id,
            config.db.collections.events,
            eventId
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
                error: "Forbidden: Cannot delete events for other users"
              }, 403);
            }
          }
    
          const result = await db.deleteDocuments(
            config.db.id,
            config.db.collections.events,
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
          error: "Either eventId or userId must be provided"
        }, 400);

      } catch (err) {
        logger.error(`handleDeleteEvents`, err);
        error(`handleDeleteEvents ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    }
  };
}