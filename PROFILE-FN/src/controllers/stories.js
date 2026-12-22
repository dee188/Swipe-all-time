import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { DocumentSanitizer } from '../utils/helpers/index.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleViewStorySchema, handleDeleteStorySchema, handleCreateStorySchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';

export function makeStoriesController(client, log, error) {
  const logger = createLogger();
  const db = new Databases(client);

  return {

    /** GET /api/v1/stories/me */
    async handleGetMyStories(req, res) {
      const limit  = parseInt(req.query.limit) || 20;
      const cursor = req.query.cursor || null;
      const nowSec = Math.floor(Date.now() / 1000);

      try {
        // ---- AuthZ (same pattern as your other handlers)
        const currentUser = req.user;

        // 1) Fetch my unexpired stories
        const queries = [
          Query.equal('userid', currentUser.$id),
          Query.greaterThan('expiresAt', nowSec),   // unexpired
          Query.limit(limit),
          Query.orderDesc('$createdAt'),
        ];
        if (cursor) queries.push(Query.cursorAfter(cursor));

        const storiesRes = await db.listDocuments(
          config.db.id,
          config.db.collections.stories,
          queries
        );

        if (!storiesRes.total || !storiesRes.documents.length) {
          return res.json({
            statusCode: 200,
            success: true,
            data: { items: [], pageInfo: { count: 0 } }
          }, 200);
        }


        // 2) Load my profile ONCE and sanitize it (include profileImg)
        const profRes = await db.getDocument(
          config.db.id,
          config.db.collections.profiles,
          currentUser.$id
        )

        const sanitizedArr = DocumentSanitizer.sanitize(
          [profRes],
          ['$id', 'name', 'profileImg']
        );


        // 2) View counts (cheap: 1-row query per story, read .total)
        let viewCounts = new Map();
        if (config.db.collections.storyViewers) {
          const storyIds = storiesRes.documents.map(s => s.$id);
          const countsEntries = await Promise.all(
            storyIds.map(id =>
              db.listDocuments(
                config.db.id,
                config.db.collections.storyViewers,
                [ Query.equal('storyId', id), Query.limit(1) ]
              ).then(r => [id, r.total])
            )
          );
          viewCounts = new Map(countsEntries);
        }

        // 3) Shape response
        const items = storiesRes.documents.map(s => ({
          storyId: s.$id,
          createdAt: s.$createdAt,
          expiresAt: s.expiresAt,
          mediaurl: s.mediaurl ?? undefined,
          mediaType: s.mediaType ?? undefined,
          caption: s.caption ?? undefined,
          viewCount: viewCounts.get(s.$id) || 0,
          user: sanitizedArr
        }));

        const last = storiesRes.documents[storiesRes.documents.length - 1];
        const cursorNext = last ? last.$id : undefined;

        return res.json({
          statusCode: 200,
          success: true,
          data: { items, pageInfo: { cursorNext, count: items.length } }
        }, 200);

      } catch (err) {
        logger.error(`handleGetMyStories`, err);
        error(`handleGetMyStories ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** GET /api/v1/stories */
    async handleGetStories(req, res) {
      const limit  = parseInt(req.query.limit) || 20;
      const userId = req.query.userId || null;
      const cursor = req.query.cursor || null;
      const nowSec = Math.floor(Date.now() / 1000);

      try {
        // ---- AuthZ (same pattern as your other handlers)
        const currentUser = req.user;
        if (hasRequiredLabels(currentUser, userLabels)) {
          if (!userId) {
            return res.json({ statusCode: 401, statusMessage: "Unauthorized", error: "Unauthorized user" }, 401);
          }
          if (currentUser.$id !== userId) {
            return res.json({ statusCode: 403, statusMessage: "Forbidden", error: "You are not allowed" }, 403);
          }
        }

        // 1) Fetch conversations for this user to derive partnerIds
        const convos = await db.listDocuments(
          config.db.id,
          config.db.collections.conversations,
          [
            Query.equal('userIds', userId),     // array contains userId
            Query.limit(100),
            Query.orderDesc('lastMessageAt'),
            Query.orderDesc('$createdAt'),
          ]
        );

        if (!convos.total || !convos.documents.length) {
          return res.json({
            statusCode: 200, success: true,
            data: { items: [], pageInfo: { count: 0 } }
          }, 200);
        }

        const partnerIds = convos.documents
          .map(c => (Array.isArray(c.userIds) ? c.userIds : []).find(u => u !== userId))
          .filter(Boolean);

        if (!partnerIds.length) {
          return res.json({
            statusCode: 200, success: true,
            data: { items: [], pageInfo: { count: 0 } }
          }, 200);
        }

        // 2) (Optional) respect blocks/mutes — uncomment if/when you add those collections
        // if (config.db.collections.blocks) {
        //   const blocks = await db.listDocuments(
        //     config.db.id,
        //     config.db.collections.blocks,
        //     [ Query.equal('blockerId', userId), Query.equal('blockedId', partnerIds), Query.limit(partnerIds.length || 1) ]
        //   );
        //   const blocked = new Set(blocks.documents.map(b => b.blockedId));
        //   partnerIds = partnerIds.filter(id => !blocked.has(id));
        // }
        // if (config.db.collections.mutes) {
        //   const mutes = await db.listDocuments(
        //     config.db.id,
        //     config.db.collections.mutes,
        //     [ Query.equal('muterId', userId), Query.equal('mutedId', partnerIds), Query.limit(partnerIds.length || 1) ]
        //   );
        //   const muted = new Set(mutes.documents.map(m => m.mutedId));
        //   partnerIds = partnerIds.filter(id => !muted.has(id));
        // }

        if (!partnerIds.length) {
          return res.json({
            statusCode: 200, success: true,
            data: { items: [], pageInfo: { count: 0 } }
          }, 200);
        }

        // 3) Fetch stories authored by matched partners that are still active
        const storyQueries = [
          Query.equal('userid', partnerIds),         // IN query on stories.userid
          Query.greaterThan('expiresAt', nowSec),    // not expired (expiresAt is Integer)
          Query.limit(limit),
          Query.orderDesc('$createdAt'),
        ];
        if (cursor) storyQueries.push(Query.cursorAfter(cursor));

        const storiesRes = await db.listDocuments(
          config.db.id,
          config.db.collections.stories,
          storyQueries
        );

        if (!storiesRes.total || !storiesRes.documents.length) {
          return res.json({
            statusCode: 200, success: true,
            data: { items: [], pageInfo: { count: 0 } }
          }, 200);
        }

        // 4) Load author profiles in batch
        const authorIds = Array.from(new Set(storiesRes.documents.map(s => s.userid))).filter(Boolean);
        const authorsRes = authorIds.length
          ? await db.listDocuments(
              config.db.id,
              config.db.collections.profiles,
              [ Query.equal('$id', authorIds), Query.limit(authorIds.length || 1) ]
            )
          : { documents: [] };
        const authorsById = new Map(authorsRes.documents.map(a => [a.$id, a]));

        // 5) View counts (one tiny query per story to read total)
        let viewCounts = new Map();
        if (config.db.collections.storyViewers) {
          const storyIds = storiesRes.documents.map(s => s.$id);
          const countsEntries = await Promise.all(
            storyIds.map(id =>
              db.listDocuments(
                config.db.id,
                config.db.collections.storyViewers,
                [ Query.equal('storyId', id), Query.limit(1) ] // we only need .total
              ).then(r => [id, r.total])
            )
          );
          viewCounts = new Map(countsEntries);
        }

        // 6) Shape response
        const items = storiesRes.documents.map(s => {
          const author = authorsById.get(s.userid);
          return {
            storyId: s.$id,
            userId: s.userid,
            createdAt: s.$createdAt,
            expiresAt: s.expiresAt,
            mediaurl: s.mediaurl ?? null,
            mediaType: s.mediaType ?? null,
            caption: s.caption ?? null,
            viewCount: viewCounts.get(s.$id) || 0,
            author: author
              ? DocumentSanitizer.sanitize([author], ['$id','name','profileImg'])
              : { $id: s.userid, missing: true },
          };
        });

        const last = storiesRes.documents[storiesRes.documents.length - 1];
        const cursorNext = last ? last.$id : undefined;

        return res.json({
          statusCode: 200,
          success: true,
          data: { items, pageInfo: { cursorNext, count: items.length } }
        }, 200);

      } catch (err) {
        logger.error(`handleGetStories`, err);
        error(`handleGetStories ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/stories */
    async handleCreateStory(req, res) {
      const payload = req.bodyJson;
      const validated = handleCreateStorySchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      try {

        const { userId, mediaType, caption = null, mediaId = null, visibility, ttlSeconds } = validated.data;

        let mediaurl = null;
        if(mediaId) {
          mediaurl = `${config.endpoint}/storage/buckets/${config.db.buckets.stories}/files/${mediaId}/preview?project=${config.projectId}`;
        }

        const currentUser = req.user;
        if (hasRequiredLabels(currentUser, userLabels)) {
          if (!userId) {
            return res.json({
              statusCode: 401,
              statusMessage: 'Unauthorized',
              error: 'Unauthorized user',
            }, 401);
          }
          if (currentUser.$id !== userId) {
            return res.json({
              statusCode: 403,
              statusMessage: 'Forbidden',
              error: 'You are not allowed',
            }, 403);
          }
        }

        // ---- Compute expiry (use epoch seconds to match your Integer attribute) ----
        const ttl = Number.isInteger(ttlSeconds) ? ttlSeconds : 24 * 3600; // default 24h
        const nowSec = Math.floor(Date.now() / 1000);
        const expiresAt = nowSec + ttl;

        // ---- Create with owner-scoped permissions (+ Admin) ----
        const permissions = [
          Permission.read(Role.user(userId)),
          Permission.write(Role.user(userId)),
          Permission.delete(Role.user(userId)),

          Permission.read(Role.team('Admin')),
          Permission.write(Role.team('Admin')),
          Permission.delete(Role.team('Admin')),
        ];

        const doc = await db.createDocument(
          config.db.id,
          config.db.collections.stories,
          ID.unique(),
          {
            userid: userId,
            mediaurl: mediaurl || null,
            mediaType,
            caption,
            viewers: [],
            likes: [],
            // visibility: !!visibility,
            expiresAt,
          },
          permissions
        );

        return res.json({
          statusCode: 201,
          success: true,
          data: {
            storyId: doc.$id,
            userid: doc.userid,
            mediaurl: doc.mediaurl ?? undefined,
            mediaType: doc.mediaType,
            caption: doc.caption ?? undefined,
            // visibility: doc.visibility,
            expiresAt: doc.expiresAt,
            createdAt: doc.$createdAt,
          },
        }, 201);

      } catch (err) {
        logger.error(`handleCreateStory`, err);
        error(`handleCreateStory ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** DELETE /api/v1/stories */
    async handleDeleteStory(req, res) {
      const payload = req.bodyJson;
      const validated = handleDeleteStorySchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      
      try {

        const { storyId, userId } = validated.data;
        const currentUser = req.user;
        
        if (storyId) {
          const story = await db.getDocument(
            config.db.id,
            config.db.collections.stories,
            storyId
          );
    
          if (!story) {
            return res.json({
              statusCode: 404,
              statusMessage: "not_found",
              error: "Story not found" 
            }, 404);
          }        
    
          await db.deleteDocument(
            config.db.id,
            config.db.collections.stories,
            storyId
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
            config.db.collections.stories,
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
          error: "Either storyId or userId must be provided"
        }, 400);

      } catch (err) {
        logger.error(`handleDeleteStory`, err);
        error(`handleDeleteStory ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/stories/:storyId/view */
    async handleViewStory(req, res) {
      try {

        const storyId = req.params.storyId || req.bodyJson?.storyId || null;
        const payload = req.bodyJson || {};
        const validated = handleViewStorySchema.safeParse({ ...payload, storyId });
        if (!validated.success) return ErrorHelper.zod(validated.error, res);

        const { userId } = validated.data;

        const currentUser = req.user;
        if (hasRequiredLabels(currentUser, userLabels)) {
          if (!userId) {
            return res.json({
              statusCode: 401,
              statusMessage: 'Unauthorized',
              error: 'Unauthorized user',
            }, 401);
          }
          if (currentUser.$id !== userId) {
            return res.json({
              statusCode: 403,
              statusMessage: 'Forbidden',
              error: 'You are not allowed',
            }, 403);
          }
        }

        if (!storyId) {
          return res.json({ statusCode: 400, statusMessage: 'Bad Request', error: 'storyId is required' }, 400);
        }

        // 1) Load story & validate state
        const story = await db.getDocument(config.db.id, config.db.collections.stories, storyId);
        if (!story) {
          return res.json({ statusCode: 404, statusMessage: 'Not Found', error: 'Story not found' }, 404);
        }

        const nowSec = Math.floor(Date.now() / 1000);
        const authorId = story.userid;

        if (authorId === userId) {
          // Optional: ignore self-views; return success without writing a viewer row.
          return res.json({ statusCode: 204, success: true }, 204);
        }

        if (!story.visibility) {
          return res.json({ statusCode: 403, statusMessage: 'Forbidden', error: 'Story is not visible' }, 403);
        }
        if (typeof story.expiresAt !== 'number' || story.expiresAt <= nowSec) {
          return res.json({ statusCode: 410, statusMessage: 'Gone', error: 'Story expired' }, 410);
        }

        // 2) Ensure viewer is matched to author (both IDs present in a conversation doc)
        const matchCheck = await db.listDocuments(
          config.db.id,
          config.db.collections.conversations,
          [
            Query.equal('userIds', userId),
            Query.equal('userIds', authorId),
            Query.limit(1),
          ]
        );
        if (!matchCheck.total) {
          return res.json({ statusCode: 403, statusMessage: 'Forbidden', error: 'Not allowed to view this story' }, 403);
        }

        // (Optional) Respect blocks/mutes if you created those collections:
        // - Check BLOCKS where blockerId=userId and blockedId=authorId (and vice versa if desired)
        // - Check MUTES where muterId=userId and mutedId=authorId with scope in ['stories','all']

        // 3) Upsert viewer row
        const viewersCol = config.db.collections.storyViewers;
        const existing = await db.listDocuments(
          config.db.id,
          viewersCol,
          [ Query.equal('storyId', storyId), Query.equal('viewerId', userId), Query.limit(1) ]
        );

        const permissions = [
          // allow author & viewer to READ; Admin full access
          Permission.read(Role.user(authorId)),
          Permission.read(Role.user(userId)),

          Permission.read(Role.team('Admin')),
          Permission.write(Role.team('Admin')),
          Permission.delete(Role.team('Admin')),
        ];

        let viewerDoc;
        if (existing.total && existing.documents.length) {
          // refresh viewedAt
          const docId = existing.documents[0].$id;
          viewerDoc = await db.updateDocument(
            config.db.id,
            viewersCol,
            docId,
            { viewedAt: nowSec },
            existing.documents[0].$permissions // keep existing perms
          );
        } else {
          viewerDoc = await db.createDocument(
            config.db.id,
            viewersCol,
            ID.unique(),
            { storyId, viewerId: userId, viewedAt: nowSec },
            permissions
          );
        }

        return res.json({
          statusCode: 200,
          success: true,
          data: { storyId, viewerId: userId, viewedAt: viewerDoc.viewedAt }
        }, 200);

      } catch (err) {
        logger.error(`handleViewStory`, err);
        error(`handleViewStory ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** GET /api/v1/stories/:storyId/viewers */
    async handleListStoryViewers(req, res) {
      try {
        const storyId = req.params.storyId || req.query.storyId || null;
        const limit   = parseInt(req.query.limit) || 30;
        const cursor  = req.query.cursor || null;

        const currentUser = req.user;
        if (!storyId) {
          return res.json({ statusCode: 400, statusMessage: 'Bad Request', error: 'storyId is required' }, 400);
        }

        // Load story to confirm ownership
        const story = await db.getDocument(config.db.id, config.db.collections.stories, storyId);
        if (!story) {
          return res.json({ statusCode: 404, statusMessage: 'Not Found', error: 'Story not found' }, 404);
        }

        if (hasRequiredLabels(currentUser, userLabels)) {
          if (currentUser.$id !== story.userid) {
            return res.json({ statusCode: 403, statusMessage: 'Forbidden', error: 'Only the owner can view viewers' }, 403);
          }
        }

        const queries = [
          Query.equal('storyId', storyId),
          Query.limit(limit),
          Query.orderDesc('viewedAt'),
          Query.orderDesc('$createdAt'),
        ];
        if (cursor) queries.push(Query.cursorAfter(cursor));

        const viewersRes = await db.listDocuments(
          config.db.id,
          config.db.collections.storyViewers,
          queries
        );

        if (!viewersRes.total || !viewersRes.documents.length) {
          return res.json({
            statusCode: 200, success: true,
            data: { items: [], pageInfo: { count: 0 } }
          }, 200);
        }

        const viewerIds = Array.from(new Set(viewersRes.documents.map(v => v.viewerId))).filter(Boolean);
        const profilesRes = viewerIds.length
          ? await db.listDocuments(
              config.db.id,
              config.db.collections.profiles,
              [ Query.equal('$id', viewerIds), Query.limit(viewerIds.length || 1) ]
            )
          : { documents: [] };
        const profilesById = new Map(profilesRes.documents.map(p => [p.$id, p]));

        const items = viewersRes.documents.map(v => {
          const prof = profilesById.get(v.viewerId);
          return {
            viewerId: v.viewerId,
            viewedAt: v.viewedAt,
            profile: prof ? DocumentSanitizer.sanitize([prof], ['$id','name','profileImg']) : { $id: v.viewerId, missing: true },
          };
        });

        const last = viewersRes.documents[viewersRes.documents.length - 1];
        const cursorNext = last ? last.$id : undefined;

        return res.json({
          statusCode: 200,
          success: true,
          data: { items, pageInfo: { cursorNext, count: items.length } }
        }, 200);

      } catch (err) {
        logger.error(`handleListStoryViewers`, err);
        error(`handleListStoryViewers ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    }


  };
}