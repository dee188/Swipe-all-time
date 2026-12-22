import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { DocumentSanitizer } from '../utils/helpers/index.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleCreateReviewSchema, handleUpdateReviewSchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';


export function makeReviewsController(client, log, error) {
  const logger = createLogger();
  const db = new Databases(client);

  return {

    /** GET /api/v1/reviews */
    async handleFetchReviews(req, res) {
      try {
        const { userId, therapistId, bookingId, limit, cursor } = req.query || {};
        const limitParam = parseInt(limit, 10) || 20;
    
        // 1. Build filters
        const filters = [];
        if (userId) filters.push(Query.equal("userId", userId));
        if (therapistId) filters.push(Query.equal("therapistId", therapistId));
        if (bookingId) filters.push(Query.equal("bookingId", bookingId));
        if (cursor) filters.push(Query.cursorAfter(cursor));
    
        // 2. Fetch reviews
        const reviewsRes = await db.listDocuments(
          config.db.id,
          config.db.collections.reviews,
          filters.length ? filters : undefined,
          limitParam
        );
    
        const reviews = reviewsRes.documents || [];
        if (reviews.length === 0) {
          return res.json({
            statusCode: 200,
            success: true,
            documents: [],
            total: 0,
            nextCursor: null
          }, 200);
        }
    
        // 3. Collect unique userIds
        const userIds = Array.from(new Set(reviews.map(r => r.userId).filter(Boolean)));
    
        // 4. Fetch user profiles in chunks (Appwrite has ~100 ID limit per query)
        const chunkSize = 100;
        const userIdChunks = [];
        for (let i = 0; i < userIds.length; i += chunkSize) {
          userIdChunks.push(userIds.slice(i, i + chunkSize));
        }
    
        let profileDocs = [];
        if (userIdChunks.length > 0) {
          const chunkResults = await Promise.all(
            userIdChunks.map(ids =>
              db.listDocuments(
                config.db.id,
                config.db.collections.profiles,
                [Query.equal("$id", ids), Query.limit(ids.length)]
              )
            )
          );
          profileDocs = chunkResults.flatMap(r => r.documents || []);
        }
    
        // 5. Map profiles by ID (only needed fields)
        const profileMap = new Map(
          profileDocs.map(p => {
            const fullImgPath = p.profileImg
              ? `${config.endpoint}/storage/buckets/${config.db.buckets.images}/files/${p.profileImg}/preview?project=${config.projectId}`
              : null;
    
            return [
              p.$id,
              {
                name: p.name || null,
                profileImg: fullImgPath
              }
            ];
          })
        );
    
        // 6. Sanitize reviews + attach user profile
        const documents = reviews.map(review => ({
          ...DocumentSanitizer.sanitize([review], [
            "$id",
            "therapistId",
            "userId",
            "bookingId",
            "rating",
            "comment",
            "createdAt"
          ])[0],
          user: profileMap.get(review.userId) || null
        }));
    
        // 7. Pagination cursor
        const nextCursor = reviews.length > 0 ? reviews[reviews.length - 1].$id : null;
    
        return res.json({
          statusCode: 200,
          success: true,
          documents,
          total: reviewsRes.total,
          nextCursor
        }, 200);
    
      } catch (err) {
        logger.error("handleFetchReviews", err);
        error(`handleFetchReviews ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/reviews */
    async handleCreateReviews(req, res) {
      const payload = req.bodyJson;
      const validated = handleCreateReviewSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      try {

          const isPublished = true;
          const { userId, therapistId, bookingId, rating, comment } = validated.data;
          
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
            config.db.collections.therapistBookings,
            bookingId
          )

          await db.getDocument(
            config.db.id,
            config.db.collections.profiles,
            userId
          )

          const updateFields = {
            ...(userId !== undefined && { userId }),
            ...(therapistId !== undefined && { therapistId }),
            ...(bookingId !== undefined && { bookingId }),
            ...(rating !== undefined && { rating }),
            ...(comment !== undefined && { comment }),
            ...(isPublished !== undefined && { isPublished }),
          };

          await db.createDocument(
            config.db.id,
            config.db.collections.reviews,
            ID.unique(),
            updateFields
          )

          return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleCreateReviews`, err);
        error(`handleCreateReviews ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** PATCH /api/v1/reviews */
    async handleUpdateReviews(req, res) {
      const payload = req.bodyJson;
      const validated = handleUpdateReviewSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      try {

        const { reviewId, userId } = validated.data;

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
            config.db.collections.reviews,
            reviewId,
          )

          await db.updateDocument(
            config.db.id,
            config.db.collections.reviews,
            reviewId,
            { isPublished: false },
          )
          
        return res.json({ statusCode: 200, success: true}, 200);
      } catch (err) {
        logger.error(`handleUpdateReviews`, err);
        error(`handleUpdateReviews ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },
  };
}