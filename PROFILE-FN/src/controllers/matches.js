import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleCreateMatchSchema, handleCreateChatSchema } from '../utils/helpers/validation.js';
import { DocumentSanitizer } from '../utils/helpers/index.js';
import { config } from '../config/env.js';


export function makeChatMatchingController(client, log, error) {
  const logger = createLogger();
  const db = new Databases(client);
  const SYSTEM_PLACEHOLDER = { $id: 'system', name: 'System', profileImg: 'https://fra.cloud.appwrite.io/v1/storage/buckets/68726e150021e34cd92b/files/68726e5800014bd73c13/preview?project=6863ffb80023d0b615b0&width=400&quality=80' };

  return {

    // soft‑notify on like if receiver disabled push (badge/inbox entry)
    // analytics events: swipe_like, match_created
    // abuse controls: per‑minute swipe caps, heuristic flags
    // blocklist enforcement everywhere (swipes, matches, chat)

    async incrementReachStats(userId) {
      const statsDoc = await db.getDocument(config.db.id, config.db.collections.stats, userId);
      const newReach = (statsDoc.reach || 0) + 1;

      await db.updateDocument(config.db.id, config.db.collections.stats, userId, {
        reach: newReach,
      });
    },

    async getUser(userId) {
      return await db.getDocument(config.db.id, config.db.collections.profiles, userId).catch(() => null);
    },
    
    async getUserSettings(userId) {
      try {
        const res = await db.listDocuments(
          config.db.id,
          config.db.collections.notifications,
          [Query.equal('userId', userId), Query.limit(1)]
        );
        return res.total ? res.documents[0] : null;
      } catch {
        return null;
      }
    },


    // shouldNotify(prefs: any, type: 'like' | 'match' | 'chat') {
    shouldNotify(prefs, type) {
      if (!prefs) return true;
      if (prefs.turnOffAllNotifications) return false;
      if (prefs.turnOnAllNotifications) return true;
      switch (type) {
        case 'like':  return !!prefs.likesNotifications;
        case 'match': return !!prefs.matchNotifications;
        case 'chat':  return !!prefs.chatNotifications;
        default:      return true;
      }
    },

    /** Push wrapper that respects prefs + fcmTokens.
     *  Replace the mocked section with firebase-admin or your push provider.
     */
    // userId: string,
    // payload: { title: string; body: string; data?: Record<string, string> & { type?: 'like' | 'match' | 'chat' } }
    async sendPushToUser(userId, payload) {
      await db.createDocument(
        config.db.id, 
        config.db.collections.logs,
        ID.unique(),
        { userId: userId, senderId: payload?.data?.withUserId, type: payload?.data?.type, message: payload?.body, "timestamp": Math.floor(Date.now()/1000) },
      )
      
      const prefs = await this.getUserSettings(userId);
      if (payload.data?.type && !this.shouldNotify(prefs, payload.data.type)) {
        return { skipped: true, reason: 'prefs' };
      }
      const tokens = prefs?.fcmTokens?.filter(Boolean) ?? [];
      if (!tokens.length) return { skipped: true, reason: 'no_tokens' };

      // --- Real provider call here (uncomment + wire firebase-admin, etc.)
      // const message: admin.messaging.MulticastMessage = {
      //   tokens,
      //   notification: { title: payload.title, body: payload.body },
      //   data: payload.data ?? {},
      //   android: { priority: 'high' },
      //   apns: { headers: { 'apns-priority': '10' } },
      // };
      // const res = await admin.messaging().sendEachForMulticast(message);
      // const invalid: string[] = [];
      // res.responses.forEach((r, i) => {
      //   if (!r.success) {
      //     const code = (r.error as any)?.errorInfo?.code ?? '';
      //     if (code.includes('registration-token-not-registered') || code.includes('invalid-argument')) {
      //       invalid.push(tokens[i]);
      //     }
      //   }
      // });
      // if (invalid.length) await removeFcmTokens(userId, invalid);
      // return { sent: res.successCount, failed: res.failureCount, pruned: invalid.length };

      // Mocked response while push is not wired

      return { mocked: true, tokens, payload };
    },

    async upsertConversation(matchId, userIds, senderId) {
      const existing = await db.getDocument(config.db.id, config.db.collections.conversations, matchId).catch(() => null);
      if (existing) return { created: false, conversation: existing };
    
      try {
        const conversation = await db.createDocument(
          config.db.id,
          config.db.collections.conversations,
          matchId,
          { userIds, senderId, createdAt: DocumentSanitizer.now() },
          [
            Permission.read(Role.user(userIds[0])),
            Permission.read(Role.user(userIds[1])),
            Permission.read(Role.team('Admin')),
            Permission.write(Role.team('Admin')),
            Permission.delete(Role.team('Admin')),
          ]
        );
        return { created: true, conversation };
      } catch {
        const convo = await db.getDocument(config.db.id, config.db.collections.conversations, matchId);
        return { created: false, conversation: convo };
      }
    },

    /** System message on match (once) */
    async createSystemMessage(matchId, userIds, text) {
      return db.createDocument(
        config.db.id,
        config.db.collections.messages,
        ID.unique(),
        { conversationId: matchId, senderId: 'system', kind: 'system', text, createdAt: DocumentSanitizer.now() },
        [
          Permission.read(Role.user(userIds[0])),
          Permission.read(Role.user(userIds[1])),
          Permission.read(Role.team('Admin')),
          Permission.write(Role.team('Admin')),
          Permission.delete(Role.team('Admin')),
        ]
      );
    },

    /** POST /api/v1/matches */
    // async handleCreateMatches(req, res) {
    //   const payload = req.bodyJson;
    //   const validated = handleCreateMatchSchema.safeParse(payload);
    //   if (!validated.success) return ErrorHelper.zod(validated.error, res);
    
    //   try {
    //     const { swiperUserId, targetUserId, action, matchPercentage, feature, message } = validated.data;
    
    //     if (swiperUserId === targetUserId) {
    //       return res.json({
    //         statusCode: 400,
    //         statusMessage: 'bad_request',
    //         error: 'A user cannot swipe on their own profile',
    //       }, 400);
    //     }
    
    //     const currentUser = req.user;
    //     if (hasRequiredLabels(currentUser, userLabels)) {
    //       if (!swiperUserId) {
    //         return res.json({
    //           statusCode: 401,
    //           statusMessage: "Unauthorized",
    //           error: "Unauthorized user"
    //         }, 401);
    //       }
    
    //       if (currentUser.$id !== swiperUserId) {
    //         return res.json({
    //           statusCode: 403,
    //           statusMessage: "Forbidden",
    //           error: "You are not allowed"
    //         }, 403);
    //       }
    //     }
    
    //     // Helper: check reciprocal like and create match (if any)
    //     const handleReciprocalLike = async () => {
    //       const reciprocal = await db.listDocuments(
    //         config.db.id,
    //         config.db.collections.swipes,
    //         [
    //           Query.equal('swiperUserId', targetUserId),
    //           Query.equal('targetUserId', swiperUserId),
    //           Query.equal('action', 'Like'),
    //           feature ? Query.equal('feature', feature) : null,
    //           Query.limit(1),
    //         ].filter(Boolean)
    //       );
    
    //       if (reciprocal.total > 0) {
    //         const [u1, u2] = [swiperUserId, targetUserId].sort();
    //         const matchId = DocumentSanitizer.generateMatchId(u1, u2);
    
    //         // Race-safe match creation (same as original approach)
    //         let matchDoc = await db.getDocument(config.db.id, config.db.collections.matches, matchId).catch(() => null);
    //         if (!matchDoc) {
    //           try {
    //             matchDoc = await db.createDocument(
    //               config.db.id,
    //               config.db.collections.matches,
    //               matchId,
    //               {
    //                 user1Id: u1,
    //                 user2Id: u2,
    //                 matchTimestamp: DocumentSanitizer.now(),
    //                 matchStatus: 'active',
    //                 matchPercentage: typeof matchPercentage === 'number' ? matchPercentage : null,
    //               },
    //               [
    //                 Permission.read(Role.user(u1)),
    //                 Permission.read(Role.user(u2)),
    //                 Permission.write(Role.team('Admin')),
    //                 Permission.delete(Role.team('Admin')),
    //               ]
    //             );
    //           } catch (err) {
    //             // if create failed due to race, read it
    //             matchDoc = await db.getDocument(config.db.id, config.db.collections.matches, matchId);
    //           }
    //         }
    
    //         // Conversation + system message (once)
    //         const { created: convoCreated } = await this.upsertConversation(matchId, [u1, u2], "system");
    //         if (convoCreated) {
    //           await this.createSystemMessage(matchId, [u1, u2], 'It’s a match! Say hi 👋');
    //           await db.updateDocument(
    //             config.db.id,
    //             config.db.collections.conversations,
    //             matchId,
    //             { lastMessageAt: DocumentSanitizer.now(), lastMessagePreview: 'It’s a match! Say hi 👋' }
    //           ).catch(() => {});
    //         }
    
    //         // Push to both
    //         await Promise.all([
    //           this.sendPushToUser(swiperUserId, {
    //             title: "It's a match!",
    //             body: 'You both liked each other. Say hi 👋',
    //             data: { type: 'match', matchId, withUserId: targetUserId, deeplink: `app://chat/${matchId}` },
    //           }),
    //           this.sendPushToUser(targetUserId, {
    //             title: "It's a match!",
    //             body: 'You both liked each other. Say hi 👋',
    //             data: { type: 'match', matchId, withUserId: swiperUserId, deeplink: `app://chat/${matchId}` },
    //           }),
    //         ]);
    
    //         return { isMatch: true, matchId };
    //       } else {
    //         // One-sided like: notify target
    //         await this.sendPushToUser(targetUserId, {
    //           title: 'New like',
    //           body: 'Someone liked your profile 💖',
    //           data: { type: 'like', fromUserId: swiperUserId, deeplink: `app://profile/${swiperUserId}` },
    //         });
    //         return { isMatch: false };
    //       }
    //     };
    
    //     // === DUPLICATE / EXISTING-SWIPE CHECK (ignores action here; we inspect below) ===
    //     const dup = await db.listDocuments(
    //       config.db.id,
    //       config.db.collections.swipes,
    //       [
    //         Query.equal('swiperUserId', swiperUserId),
    //         Query.equal('targetUserId', targetUserId),
    //         feature ? Query.equal('feature', feature) : null,
    //         Query.limit(1),
    //       ].filter(Boolean)
    //     );
    
    //     if (dup.total > 0) {
    //       const existingSwipe = dup.documents[0];
    
    //       // If the existing swipe has exactly the same action => handle as duplicate (original behavior)
    //       if (existingSwipe.action === action) {
    //         const [u1, u2] = [swiperUserId, targetUserId].sort();
    //         const matchId = DocumentSanitizer.generateMatchId(u1, u2);
    
    //         // Race-safe match doc check
    //         let matchDoc = await db.getDocument(config.db.id, config.db.collections.matches, matchId).catch(() => null);
    //         if (!matchDoc) {
    //           // No match yet, and this is a duplicate action: signal duplicate (same as original)
    //           return res.json({
    //             statusCode: 409,
    //             statusMessage: 'duplicate_entry',
    //             error: `Swipe already recorded as '${action}' for this target.`,
    //           }, 409);
    //         } else {
    //           // Match exists: ensure the system message + conversation preview exist (original behavior)
    //           // Use the real swiper's name (use swiperUserId, not the sorted u1) for the message
    //           const swiper = await this.getUser(swiperUserId);
    //           const msg = `${swiper.name} likes your ${feature ?? 'profile'}${message ? ` - ${message}` : ''}`;
    
    //           await this.createSystemMessage(matchId, [u1, u2], msg);
    //           await db.updateDocument(
    //             config.db.id,
    //             config.db.collections.conversations,
    //             matchId,
    //             { lastMessageAt: DocumentSanitizer.now(), lastMessagePreview: msg }
    //           ).catch(() => {});
    
    //           return res.json({ statusCode: 200, success: true }, 200);
    //         }
    //       } else if (existingSwipe.action === 'Pass' && action === 'Like') {
    //         // allowed: upgrade from Pass → Like
    //         await db.updateDocument(
    //           config.db.id,
    //           config.db.collections.swipes,
    //           existingSwipe.$id,
    //           {
    //             action: 'Like',
    //             feature: feature ?? null,
    //             percentage: matchPercentage,
    //             createdAt: DocumentSanitizer.now(),
    //           }
    //         );
          
    //         // then run reciprocal like check to maybe create a match
    //         const matchResult = await handleReciprocalLike();
    //         return res.json({ statusCode: 200, success: true, isMatch: matchResult.isMatch, matchId: matchResult.matchId ?? null }, 200);
    //       } else if (existingSwipe.action === 'Like' && action === 'Pass') {
    //         // not allowed: once you like, you can’t undo
    //         return res.json({
    //           statusCode: 409,
    //           statusMessage: 'like_locked',
    //           error: `Cannot change a 'Like' to 'Pass' once recorded.`,
    //         }, 409);
    //       }
    
    //       // If action is different => overwrite the existing swipe with the new action
    //       await db.updateDocument(
    //         config.db.id,
    //         config.db.collections.swipes,
    //         existingSwipe.$id,
    //         {
    //           action,
    //           feature: feature ?? null,
    //           percentage: matchPercentage,
    //           createdAt: DocumentSanitizer.now(),
    //         }
    //       );
    
    //       // If new action is Like -> check reciprocal and possibly create match
    //       if (action === 'Like') {
    //         const matchResult = await handleReciprocalLike();
    //         return res.json({ statusCode: 200, success: true, isMatch: matchResult.isMatch, matchId: matchResult.matchId ?? null }, 200);
    //       }
    
    //       // Pass or other action: nothing else to do (once matched, stays matched)
    //       return res.json({ statusCode: 200, success: true }, 200);
    //     }
    
    //     // === No existing swipe: create new one ===
    //     await db.createDocument(
    //       config.db.id,
    //       config.db.collections.swipes,
    //       ID.unique(),
    //       {
    //         swiperUserId,
    //         targetUserId,
    //         action, // "Like" | "Pass"
    //         feature: feature ?? null,
    //         percentage: matchPercentage,
    //         createdAt: DocumentSanitizer.now(),
    //       },
    //       [
    //         Permission.read(Role.user(swiperUserId)),
    //         Permission.read(Role.user(targetUserId)),
    //         Permission.read(Role.team('Admin')),
    //         Permission.write(Role.team('Admin')),
    //         Permission.delete(Role.team('Admin')),
    //       ]
    //     );
    
    //     // If this is a Like, check reciprocal
    //     if (action === 'Like') {
    //       const matchResult = await handleReciprocalLike();
    //       return res.json({ statusCode: 201, success: true, isMatch: matchResult.isMatch, matchId: matchResult.matchId ?? null }, 201);
    //     }
    
    //     // Created a non-like swipe
    //     return res.json({ statusCode: 201, success: true }, 201);
    
    //   } catch (err) {
    //     logger.error('handleCreateMatches', err);
    //     return ErrorHelper.handle(err, res);
    //   }
    // },
    async handleFetchMatches(req, res) {
      try {
        const limit  = parseInt(req.query.limit, 10) || 20;
        const userId = req.query.userId || null;
        const cursor = req.query.cursor || null;
    
        const currentUser = req.user;
        if (hasRequiredLabels(currentUser, userLabels)) {
          if (!userId) {
            return res.json({
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user",
            }, 401);
          }
          if (currentUser.$id !== userId) {
            return res.json({
              statusCode: 403,
              statusMessage: "Forbidden",
              error: "You are not allowed",
            }, 403);
          }
        }
    
        const queries = [
          Query.equal('userIds', userId),
          Query.limit(limit),
          Query.orderDesc('lastMessageAt'),
          Query.orderDesc('$createdAt'),
        ];
        if (cursor) queries.push(Query.cursorAfter(cursor));
    
        // 1) Fetch conversations
        const convos = await db.listDocuments(
          config.db.id,
          config.db.collections.conversations,
          queries
        );
    
        const docs = convos.documents || [];
        if (!convos.total || docs.length === 0) {
          return res.json({
            statusCode: 200,
            success: true,
            data: { items: [], pageInfo: { count: 0 } },
          }, 200);
        }
    
        // 2) Partner IDs (deduped)
        const partnerIds = Array.from(new Set(
          docs
            .map(c => (Array.isArray(c.userIds) ? c.userIds : []).find(u => u !== userId))
            .filter(Boolean)
        ));
    
        if (partnerIds.length === 0) {
          // No partners found — unlikely, but cheap guard
          const last = docs[docs.length - 1];
          return res.json({
            statusCode: 200,
            success: true,
            data: {
              items: docs.map(c => ({
                matchId: c.$id,
                matchedAt: c.createdAt ?? DocumentSanitizer.toEpoch?.(c.$createdAt) ?? c.$createdAt,
                lastMessageAt: c.lastMessageAt ?? null,
                lastMessagePreview: c.lastMessagePreview ?? null,
                matchPercentage: null,
                userDetail: { missing: true },
              })),
              pageInfo: { cursorNext: last ? last.$id : undefined, count: docs.length },
            },
          }, 200);
        }
    
        // If partnerIds could exceed Appwrite's per-query limit, chunk them
        const chunk = (arr, size) => {
          const out = [];
          for (let i = 0; i < arr.length; i += size) out.push(arr.slice(i, i + size));
          return out;
        };
        const CHUNK = 100; // adjust to your Appwrite limit; safe default
        const idChunks = partnerIds.length > CHUNK ? chunk(partnerIds, CHUNK) : [partnerIds];
    
        // 3) Batch load: profiles, locations, matches (both orientations)
        const profilesPromises = idChunks.map(ids =>
          db.listDocuments(
            config.db.id,
            config.db.collections.profiles,
            [ Query.equal('$id', ids), Query.limit(Math.max(ids.length, 1)) ]
          )
        );
        const locationsPromises = idChunks.map(ids =>
          db.listDocuments(
            config.db.id,
            config.db.collections.locations,
            [ Query.equal('$id', ids), Query.limit(Math.max(ids.length, 1)) ]
          )
        );
        const matchesAPromises = idChunks.map(ids =>
          db.listDocuments(
            config.db.id,
            config.db.collections.matches,
            [
              Query.equal('user1Id', userId),
              Query.equal('user2Id', ids),
              Query.equal('matchStatus', 'active'),
              Query.limit(Math.max(ids.length, 1)),
            ]
          )
        );
        const matchesBPromises = idChunks.map(ids =>
          db.listDocuments(
            config.db.id,
            config.db.collections.matches,
            [
              Query.equal('user2Id', userId),
              Query.equal('user1Id', ids),
              Query.equal('matchStatus', 'active'),
              Query.limit(Math.max(ids.length, 1)),
            ]
          )
        );
    
        const [usersList, geosList, matchesAList, matchesBList] = await Promise.all([
          Promise.all(profilesPromises),
          Promise.all(locationsPromises),
          Promise.all(matchesAPromises),
          Promise.all(matchesBPromises),
        ]);

        log(`matchesAList ${JSON.stringify(matchesAList)}`)
        log(`matchesBList ${JSON.stringify(matchesBList)}`)
    
        // Flatten results
        const users = usersList.flatMap(r => r.documents || []);
        const geos  = geosList.flatMap(r => r.documents || []);
        const mA    = matchesAList.flatMap(r => r.documents || []);
        const mB    = matchesBList.flatMap(r => r.documents || []);
    
        // 4) Merge profile + location (keyed by $id == userId)
        const mergedByUserId = new Map();
        for (let i = 0; i < users.length; i++) {
          const u = users[i];
          mergedByUserId.set(u.$id, u); // no spread; we sanitize later anyway
        }
        for (let i = 0; i < geos.length; i++) {
          const g = geos[i];
          const existing = mergedByUserId.get(g.$id);
          if (existing) {
            // attach only the fields you actually return to avoid bloat
            if ('address' in g) existing.address = g.address;
            if ('city' in g) existing.city = g.city;
            if ('country' in g) existing.country = g.country;
            if ('postalCode' in g) existing.postalCode = g.postalCode;
          } else {
            // create a minimal object with only needed fields
            mergedByUserId.set(g.$id, {
              $id: g.$id,
              address: g.address,
              city: g.city,
              country: g.country,
              postalCode: g.postalCode,
            });
          }
        }
    
        // 5) Match doc by partnerId (prefer latest, active; ignore blockedBy me)
        const matchByPartnerId = new Map();
        const consider = (doc, partner) => {
          if (!doc) return;
          if (doc.matchStatus && doc.matchStatus !== 'active') return;
          if (doc.blockedBy && doc.blockedBy === userId) return;
          const prev = matchByPartnerId.get(partner);
          if (!prev || (doc.matchTimestamp ?? 0) > (prev.matchTimestamp ?? 0)) {
            matchByPartnerId.set(partner, doc);
          }
        };
        for (let i = 0; i < mA.length; i++) consider(mA[i], mA[i].user2Id);
        for (let i = 0; i < mB.length; i++) consider(mB[i], mB[i].user1Id);
    
        // Small helper to sanitize a single doc without array wrap
        const sanitizeOne = (doc, allowed) => {
          if (!doc) return null;
          if (!allowed || allowed.length === 0) return doc;
          const out = {};
          for (let i = 0; i < allowed.length; i++) {
            const k = allowed[i];
            if (k in doc) out[k] = doc[k];
          }
          return out;
        };
    
        const allow = ['$id', 'name', 'dateOfBirth', 'address', 'city', 'country', 'profileImg', 'postalCode'];
    
        // 6) Shape items
        const items = docs.map((c) => {
          const arr = Array.isArray(c.userIds) ? c.userIds : [];
          const partnerId = arr.find((u) => u !== userId);
    
          const partnerDoc = partnerId ? mergedByUserId.get(partnerId) : null;
          const userDetail = partnerDoc
            ? sanitizeOne(partnerDoc, allow)
            : { $id: partnerId, missing: true };
    
          const matchDoc = partnerId ? matchByPartnerId.get(partnerId) : null;
    
          return {
            matchId: c.$id,
            matchedAt: c.createdAt ?? DocumentSanitizer.toEpoch?.(c.$createdAt) ?? c.$createdAt,
            lastMessageAt: c.lastMessageAt ?? null,
            lastMessagePreview: c.lastMessagePreview ?? null,
            matchPercentage: matchDoc?.matchPercentage ?? null,
            userDetail,
          };
        });
    
        // 7) Cursor
        const last = docs[docs.length - 1];
        const cursorNext = last ? last.$id : undefined;
    
        return res.json({
          statusCode: 200,
          success: true,
          data: {
            items,
            pageInfo: { cursorNext, count: items.length },
          },
        }, 200);
    
      } catch (err) {
        logger.error(`handleFetchMatches`, err);
        error(`handleFetchMatches ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/like */
    async handleCreateMatches(req, res) {
      const payload = req.bodyJson;
      const validated = handleCreateMatchSchema.safeParse(payload);
      if (!validated.success) return ErrorHelper.zod(validated.error, res);
    
      try {
        const { swiperUserId, targetUserId, action, matchPercentage, feature, message } = validated.data;
    
        if (swiperUserId === targetUserId) {
          return res.json({
            statusCode: 400,
            statusMessage: 'bad_request',
            error: 'A user cannot swipe on their own profile',
          }, 400);
        }

        const currentUser = req.user;
        if (hasRequiredLabels(currentUser, userLabels)) {
          if (!swiperUserId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          if (currentUser.$id !== swiperUserId) {
            return res.json({ 
              statusCode: 403,
              statusMessage: "Forbidden",
              error: "You are not allowed"
            }, 403);
          }
        }
    
        // Duplicate swipe check (idempotent)
        const dup = await db.listDocuments(
          config.db.id,
          config.db.collections.swipes,
          [
            Query.equal('swiperUserId', swiperUserId),
            Query.equal('targetUserId', targetUserId),
            Query.equal('action', action),
            feature ? Query.equal('feature', feature) : null,
            Query.limit(1),
          ].filter(Boolean)
        );

        if (dup.total > 0) {
          const [u1, u2] = [swiperUserId, targetUserId].sort();
          let matchId = DocumentSanitizer.generateMatchId(u1, u2);
          log(`matchId ${JSON.stringify(matchId)}`)
  
          // Race-safe match creation
          let matchDoc = await db.getDocument(config.db.id, config.db.collections.matches, matchId).catch(() => null);
          if (!matchDoc) {
            return res.json({
              statusCode: 409,
              statusMessage: 'duplicate_entry',
              error: `Swipe already recorded as '${action}' for this target.`,
            }, 409);
          } else {
            
            const swiper = await this.getUser(swiperUserId);
            const msg = `${swiper.name} likes your ${feature}${message ? ` - ${message}` : ''}`;

            await db.createDocument(
              config.db.id,
              config.db.collections.swipes,
              ID.unique(),
              {
                swiperUserId,
                targetUserId,
                action, // "Like" | "Pass"
                feature: feature ?? null,
                percentage: matchPercentage,
                createdAt: DocumentSanitizer.now(),
              },
              [
                Permission.read(Role.user(swiperUserId)),
                Permission.read(Role.user(targetUserId)),
                Permission.read(Role.team('Admin')),
                Permission.write(Role.team('Admin')),
                Permission.delete(Role.team('Admin')),
              ]
            );

            await this.createSystemMessage(matchId, [u1, u2],  msg);
            await db.updateDocument(
              config.db.id,
              config.db.collections.conversations,
              matchId,
              { lastMessageAt: DocumentSanitizer.now(), lastMessagePreview: msg }
            ).catch(() => {});

            await Promise.all([
              this.incrementReachStats(targetUserId),
              this.sendPushToUser(targetUserId, {
                title: 'New like',
                body: msg,
                data: { type: 'like', matchId, withUserId: swiperUserId, deeplink: `app://chat/${matchId}` },
              })
            ]);

            return res.json({statusCode: 200, success: true}, 200);
          }
        }
    
        // Create swipe
        await db.createDocument(
          config.db.id,
          config.db.collections.swipes,
          ID.unique(),
          {
            swiperUserId,
            targetUserId,
            action, // "Like" | "Pass"
            feature: feature ?? null,
            percentage: matchPercentage,
            createdAt: DocumentSanitizer.now(),
          },
          [
            Permission.read(Role.user(swiperUserId)),
            Permission.read(Role.user(targetUserId)),
            Permission.read(Role.team('Admin')),
            Permission.write(Role.team('Admin')),
            Permission.delete(Role.team('Admin')),
          ]
        );
    
        let isMatch = false;
        let matchId = null;
    
        if (action === 'Like') {
          // Reciprocal in reverse direction
          const reciprocal = await db.listDocuments(
            config.db.id,
            config.db.collections.swipes,
            [
              Query.equal('swiperUserId', targetUserId),
              Query.equal('targetUserId', swiperUserId),
              Query.equal('action', 'Like'),
              feature ? Query.equal('feature', feature) : null,
              Query.limit(1),
            ].filter(Boolean)
          );
    
          if (reciprocal.total > 0) {
            const [u1, u2] = [swiperUserId, targetUserId].sort();
            matchId = DocumentSanitizer.generateMatchId(u1, u2);
    
            // Race-safe match creation
            let matchDoc = await db.getDocument(config.db.id, config.db.collections.matches, matchId).catch(() => null);
            if (!matchDoc) {
              
              try {
                let user1 = await db.getDocument(config.db.id, config.db.collections.profiles, u1).catch(() => null);
                let user2 = await db.getDocument(config.db.id, config.db.collections.profiles, u2).catch(() => null);

                matchDoc = await db.createDocument(
                  config.db.id,
                  config.db.collections.matches,
                  matchId,
                  {
                    user1Id: u1,
                    user2Id: u2,
                    profileImg1: user1.profileImg ?? "",
                    profileImg2: user2.profileImg ?? "",
                    matchTimestamp: DocumentSanitizer.now(),
                    matchStatus: 'active',
                    matchPercentage: typeof matchPercentage === 'number' ? matchPercentage : null,
                  },
                  // [
                  //   Permission.read(Role.user(u1)),
                  //   Permission.read(Role.user(u2)),
                  //   Permission.write(Role.team('Admin')),
                  //   Permission.delete(Role.team('Admin')),
                  // ]
                  ["read(\"any\")"]
                );

                await Promise.all([
                  this.incrementReachStats(u1),
                  this.incrementReachStats(u2)
                ]);
              } catch(err) {
                log(`err ${JSON.stringify(err)}`)
                matchDoc = await db.getDocument(config.db.id, config.db.collections.matches, matchId);
              }
            }

            // Conversation + system message (once)
            const { created: convoCreated } = await this.upsertConversation(matchId, [u1, u2], "system");
            if (convoCreated) {
              await this.createSystemMessage(matchId, [u1, u2], 'It’s a match! Say hi 👋');

              // optionally also set conversation preview here
              await db.updateDocument(
                config.db.id,
                config.db.collections.conversations,
                matchId,
                { lastMessageAt: DocumentSanitizer.now(), lastMessagePreview: 'It’s a match! Say hi 👋' }
              ).catch(() => {});
            }
    
            isMatch = true;
    
            // Push to both
            log(`sendPushToUser`)
            await Promise.all([
              this.sendPushToUser(swiperUserId, {
                title: "It's a match!",
                body: 'You both liked each other. Say hi 👋',
                data: { type: 'match', matchId, withUserId: targetUserId, deeplink: `app://chat/${matchId}` },
              }),
              this.sendPushToUser(targetUserId, {
                title: "It's a match!",
                body: 'You both liked each other. Say hi 👋',
                data: { type: 'match', matchId, withUserId: swiperUserId, deeplink: `app://chat/${matchId}` },
              }),
            ]);
          } else {
            // One-sided like
            await this.sendPushToUser(targetUserId, {
              title: 'New like',
              body: 'Someone liked your profile 💖',
              data: { type: 'like', withUserId: swiperUserId, deeplink: `app://profile/${swiperUserId}` },
              // data: { type: 'like', fromUserId: swiperUserId, deeplink: `app://profile/${swiperUserId}` },
            });
          }
        }
    
        return res.json({statusCode: 201, success: true}, 201);
      } catch (err) {
        logger.error('handleCreateMatches', err);
        return ErrorHelper.handle(err, res);
      }
    },

    /** GET /api/v1/conversations */
    async handleFetchConversations(req, res) {
      try {
        const limit = parseInt(String(req.query.limit ?? '20'), 10) || 20;
        const userId = req.query.userId || null;
        const cursor = req.query.cursor || null;
        const includeProfiles = String(req.query.includeProfiles ?? 'false') === 'true';
        const includeLastMessage = String(req.query.includeLastMessage ?? 'false') === 'true';
    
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
    
        // (Optional) auth check: ensure req.auth.userId === userId or admin
        // if (req.auth.userId !== userId && !req.auth.roles?.includes('admin')) { ... }
    
        const queries = [
          Query.equal('userIds', userId),        // array contains userId
          Query.limit(limit),
          Query.orderDesc('lastMessageAt'),      // hottest chats first
          Query.orderDesc('$createdAt'),
        ];
        if (cursor) queries.push(Query.cursorAfter(cursor));
    
        // 1) conversations for this user
        const convos = await db.listDocuments(
          config.db.id,
          config.db.collections.conversations,
          queries
        );
    
        const docs = convos.documents;
        if (docs.length === 0) {
          return res.json({
            statusCode: 200,
            success: true,
            data: { items: [], pageInfo: { count: 0 } },
          }, 200);
        }
    
        // --- NEW: derive desired partner from conversations.senderId (last message sender)
        const desiredPartnerIdByConv = new Map();
        const profileIdsToFetch = new Set();
    
        docs.forEach((c) => {
          // If older rows might not have senderId yet, treat as "system"
          const pid = c.senderId || 'system';
          desiredPartnerIdByConv.set(c.$id, pid);
          if (includeProfiles && pid && pid !== 'system') {
            profileIdsToFetch.add(pid);
          }
        });
    
        // 3) optionally load sender profiles in one batch (exclude 'system')
        let usersById = null;
        if (includeProfiles && profileIdsToFetch.size) {
          const ids = Array.from(profileIdsToFetch);
          const usersRes = await db.listDocuments(
            config.db.id,
            config.db.collections.profiles,
            [Query.equal('$id', ids), Query.limit(ids.length)]
          );
          usersById = new Map();
          usersRes.documents.forEach((u) => usersById.set(u.$id, u));
        }
    
        // 4) optionally fetch last message per conversation (unchanged)
        let lastMessagesByConv = null;
        if (includeLastMessage) {
          lastMessagesByConv = new Map();
          await Promise.all(
            docs.map(async (c) => {
              const mRes = await db.listDocuments(
                config.db.id,
                config.db.collections.messages,
                [
                  Query.equal('conversationId', c.$id),
                  Query.orderDesc('createdAt'),
                  Query.limit(1),
                ]
              ).catch(() => null);
              const m = mRes && mRes.total ? mRes.documents[0] : null;
              if (m) lastMessagesByConv.set(c.$id, m);
            })
          );
        }
    
        const items = docs.map((c) => {
          const createdAt = typeof c.createdAt === 'number' ? c.createdAt : DocumentSanitizer.toEpoch(c.$createdAt);
    
          const base = {
            conversationId: c.$id,
            userIds: c.userIds,
            createdAt,
            lastMessageAt: c.lastMessageAt ?? null,
            lastMessagePreview: c.lastMessagePreview ?? null,
          };
    
          // include partner (profile of last sender) when requested
          if (includeProfiles) {
            const partnerId = desiredPartnerIdByConv.get(c.$id) || 'system';
    
            if (partnerId === 'system') {
              base.sender = SYSTEM_PLACEHOLDER;
            } else {
              const partnerDoc = usersById?.get(partnerId) || null;
              base.sender = partnerDoc
                ? DocumentSanitizer.sanitize([partnerDoc], ['$id', 'name', 'profileImg'])
                : SYSTEM_PLACEHOLDER; // sender not found in profiles -> System
            }
          }
    
          // include lastMessage payload when requested
          if (includeLastMessage && lastMessagesByConv) {
            const m = lastMessagesByConv.get(c.$id);
            base.lastMessage = m
              ? {
                  messageId: m.$id,
                  senderId: m.senderId,
                  kind: m.kind,
                  text: m.text ?? null,
                  createdAt: m.createdAt ?? DocumentSanitizer.toEpoch(m.$createdAt),
                }
              : null;
          }
    
          return base;
        });
    
        const last = docs[docs.length - 1];
        const cursorNext = last ? last.$id : undefined;
    
        return res.json({
          statusCode: 200,
          success: true,
          data: { items, pageInfo: { cursorNext, count: items.length } },
        }, 200);
    
      } catch (err) {
        logger.error('handleFetchConversations', err);
        error(`handleFetchConversations ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    /** GET /api/v1/messages */
    async  handleGetMessage(req, res) {
      const limit = parseInt(String(req.query.limit ?? '20'), 10) || 20;
      const conversationId = req.query.conversationId || null;
      const userId = req.query.userId || null;
      const cursor = req.query.cursor || null;

      try {

        const currentUser = req.user;
        if (hasRequiredLabels(currentUser, userLabels)) {
          if (!userId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          if (!conversationId) {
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

        const queries = [
          Query.equal('conversationId', conversationId),
          Query.orderDesc('$createdAt'),
          Query.limit(limit),
        ];
    
        if (cursor) {
          // cursor is a conversation document ID (== matchId)
          queries.push(Query.cursorAfter(cursor));
        }

        // 1) Fetch conversations for this user
        const convos = await db.listDocuments(
          config.db.id,
          config.db.collections.messages,
          queries
        );

        return res.json({ statusCode: 201, success: true, messages: DocumentSanitizer.sanitize(convos.documents, [ '$id', 'conversationId', 'senderId', 'text', 'readBy', 'createdAt' ]) }, 201);
      } catch (err) {
        logger.error('handleGetMessage', err);
        return ErrorHelper.handle(err, res);
      }
    },

    /** POST /api/v1/messages */
    async  handleSendMessage(req, res) {
      const payload = req.bodyJson || {};
      const validated = handleCreateChatSchema.safeParse(payload);
      if (!validated.success) return ErrorHelper.zod(validated.error, res);
    
    
      try {
        const { conversationId, senderId, text } = validated.data;

        const currentUser = req.user;
        if (hasRequiredLabels(currentUser, userLabels)) {
          if (!senderId) {
            return res.json({ 
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user" 
            }, 401);
          }

          if (currentUser.$id !== senderId) {
            return res.json({ 
              statusCode: 403,
              statusMessage: "Forbidden",
              error: "You are not allowed"
            }, 403);
          }
        }

        // conversation + participants
        const convo = await db.getDocument(
          config.db.id,
          config.db.collections.conversations,
          conversationId
        );

        if (!Array.isArray(convo.userIds) || convo.userIds.length !== 2) {
          return res.json({ statusCode: 400, error: 'Invalid conversation' }, 400);
        }
        if (!convo.userIds.includes(senderId)) {
          return res.json({ statusCode: 403, statusMessage: 'unauthorized', error: 'Not in conversation' }, 403);
        }

        const recipientId = convo.userIds.find((u) => u !== senderId);

        // text validation
        const body = (text ?? '').trim();
        if (!body) return res.json({ statusCode: 400, error: 'Message text required' }, 400);
        if (body.length > 4096) return res.json({ statusCode: 413, error: 'Message too long' }, 413);

        // create message
        const msg = await db.createDocument(
          config.db.id,
          config.db.collections.messages,
          ID.unique(),
          { conversationId, senderId, kind: 'text', text: body, createdAt: DocumentSanitizer.now() },
          [
            Permission.read(Role.user(convo.userIds[0])),
            Permission.read(Role.user(convo.userIds[1])),
            Permission.write(Role.user(senderId)),    // or keep server-only
            Permission.write(Role.team('Admin')),
            Permission.delete(Role.team('Admin')),
          ]
        );

        // update conversation preview
        await db.updateDocument(
          config.db.id,
          config.db.collections.conversations,
          conversationId,
          { senderId: senderId, lastMessageAt: DocumentSanitizer.now(), lastMessagePreview: body.slice(0, 120) }
        );

        // notify recipient
        await this.sendPushToUser(recipientId, {
          title: 'New message',
          body: body.slice(0, 80),
          data: {
            type: 'chat',
            conversationId,
            senderId,
            messageId: msg.$id,
            deeplink: `app://chat/${conversationId}`,
          },
        });

        return res.json({ statusCode: 201, success: true, messageId: msg.$id }, 201);
      } catch (err) {
        logger.error('handleSendMessage', err);
        return ErrorHelper.handle(err, res);
      }
    },

    /** GET /api/v1/stats/:id/chat */
    async handleStatsWithChatFlag(req, res) {
      try {
        const limit  = parseInt(req.query.limit, 10) || 20;
        const userId = req.params.id || null;
        const cursor = req.query.cursor || null;

        const currentUser = req.user;
        if (hasRequiredLabels(currentUser, userLabels)) {
          if (!userId) {
            return res.json({
              statusCode: 401,
              statusMessage: "Unauthorized",
              error: "Unauthorized user",
            }, 401);
          }
          if (currentUser.$id !== userId) {
            return res.json({
              statusCode: 403,
              statusMessage: "Forbidden",
              error: "You are not allowed",
            }, 403);
          }
        }

        const queries = [
          Query.equal('userIds', userId),
          Query.limit(limit),
          Query.orderDesc('lastMessageAt'),
          Query.orderDesc('$createdAt'),
        ];
        if (cursor) queries.push(Query.cursorAfter(cursor));

        // 1) Fetch conversations
        const convos = await db.listDocuments(
          config.db.id,
          config.db.collections.conversations,
          queries
        );

        const docs = convos.documents || [];
        if (!convos.total || docs.length === 0) {
          return res.json({
            statusCode: 200,
            success: true,
            data: { 
              items: [], 
              stats: {
                totalMatches: 0,
                withChatCount: 0,
                noChatCount: 0,
                withChatPercentage: 0,
                noChatPercentage: 0
              },
              pageInfo: { count: 0 } 
            },
          }, 200);
        }

        // 2) Partner IDs (deduped)
        const partnerIds = Array.from(new Set(
          docs
            .map(c => (Array.isArray(c.userIds) ? c.userIds : []).find(u => u !== userId))
            .filter(Boolean)
        ));

        if (partnerIds.length === 0) {
          // No partners found
          const last = docs[docs.length - 1];
          return res.json({
            statusCode: 200,
            success: true,
            data: {
              items: docs.map(c => ({
                matchId: c.$id,
                matchedAt: c.createdAt ?? DocumentSanitizer.toEpoch?.(c.$createdAt) ?? c.$createdAt,
                lastMessageAt: c.lastMessageAt ?? null,
                lastMessagePreview: c.lastMessagePreview ?? null,
                matchPercentage: null,
                userDetail: { missing: true },
                hasChat: !!c.lastMessageAt, // ✅ chat flag even in fallback
              })),
              stats: {
                totalMatches: docs.length,
                withChatCount: docs.filter(c => !!c.lastMessageAt).length,
                noChatCount: docs.filter(c => !c.lastMessageAt).length,
                withChatPercentage: docs.length > 0 ? Math.round(docs.filter(c => !!c.lastMessageAt).length / docs.length * 100) : 0,
                noChatPercentage: docs.length > 0 ? 100 - Math.round(docs.filter(c => !!c.lastMessageAt).length / docs.length * 100) : 0
              },
              pageInfo: { cursorNext: last ? last.$id : undefined, count: docs.length },
            },
          }, 200);
        }

        // Helper for chunking partnerIds
        const chunk = (arr, size) => {
          const out = [];
          for (let i = 0; i < arr.length; i += size) out.push(arr.slice(i, i + size));
          return out;
        };
        const CHUNK = 100;
        const idChunks = partnerIds.length > CHUNK ? chunk(partnerIds, CHUNK) : [partnerIds];

        // 3) Batch load: profiles, locations, matches (both orientations)
        const profilesPromises = idChunks.map(ids =>
          db.listDocuments(
            config.db.id,
            config.db.collections.profiles,
            [ Query.equal('$id', ids), Query.limit(Math.max(ids.length, 1)) ]
          )
        );
        const locationsPromises = idChunks.map(ids =>
          db.listDocuments(
            config.db.id,
            config.db.collections.locations,
            [ Query.equal('$id', ids), Query.limit(Math.max(ids.length, 1)) ]
          )
        );
        const matchesAPromises = idChunks.map(ids =>
          db.listDocuments(
            config.db.id,
            config.db.collections.matches,
            [
              Query.equal('user1Id', userId),
              Query.equal('user2Id', ids),
              Query.limit(Math.max(ids.length, 1)),
            ]
          )
        );
        const matchesBPromises = idChunks.map(ids =>
          db.listDocuments(
            config.db.id,
            config.db.collections.matches,
            [
              Query.equal('user2Id', userId),
              Query.equal('user1Id', ids),
              Query.limit(Math.max(ids.length, 1)),
            ]
          )
        );

        const [usersList, geosList, matchesAList, matchesBList] = await Promise.all([
          Promise.all(profilesPromises),
          Promise.all(locationsPromises),
          Promise.all(matchesAPromises),
          Promise.all(matchesBPromises),
        ]);

        // Flatten results
        const users = usersList.flatMap(r => r.documents || []);
        const geos  = geosList.flatMap(r => r.documents || []);
        const mA    = matchesAList.flatMap(r => r.documents || []);
        const mB    = matchesBList.flatMap(r => r.documents || []);

        // 4) Merge profile + location (keyed by $id == userId)
        const mergedByUserId = new Map();
        for (let i = 0; i < users.length; i++) {
          const u = users[i];
          mergedByUserId.set(u.$id, u);
        }
        for (let i = 0; i < geos.length; i++) {
          const g = geos[i];
          const existing = mergedByUserId.get(g.$id);
          if (existing) {
            if ('address' in g) existing.address = g.address;
            if ('city' in g) existing.city = g.city;
            if ('country' in g) existing.country = g.country;
            if ('postalCode' in g) existing.postalCode = g.postalCode;
          } else {
            mergedByUserId.set(g.$id, {
              $id: g.$id,
              address: g.address,
              city: g.city,
              country: g.country,
              postalCode: g.postalCode,
            });
          }
        }

        // 5) Match doc by partnerId
        const matchByPartnerId = new Map();
        const consider = (doc, partner) => {
          if (!doc) return;
          if (doc.matchStatus && doc.matchStatus !== 'active') return;
          if (doc.blockedBy && doc.blockedBy === userId) return;
          const prev = matchByPartnerId.get(partner);
          if (!prev || (doc.matchTimestamp ?? 0) > (prev.matchTimestamp ?? 0)) {
            matchByPartnerId.set(partner, doc);
          }
        };
        for (let i = 0; i < mA.length; i++) consider(mA[i], mA[i].user2Id);
        for (let i = 0; i < mB.length; i++) consider(mB[i], mB[i].user1Id);

        const sanitizeOne = (doc, allowed) => {
          if (!doc) return null;
          if (!allowed || allowed.length === 0) return doc;
          const out = {};
          for (let i = 0; i < allowed.length; i++) {
            const k = allowed[i];
            if (k in doc) out[k] = doc[k];
          }
          return out;
        };

        const allow = ['$id', 'name', 'dateOfBirth', 'address', 'city', 'country', 'profileImg', 'postalCode'];

        // 6) Shape items with chat flag
        const items = docs.map((c) => {
          const arr = Array.isArray(c.userIds) ? c.userIds : [];
          const partnerId = arr.find((u) => u !== userId);

          const partnerDoc = partnerId ? mergedByUserId.get(partnerId) : null;
          const userDetail = partnerDoc
            ? sanitizeOne(partnerDoc, allow)
            : { $id: partnerId, missing: true };

          const matchDoc = partnerId ? matchByPartnerId.get(partnerId) : null;

          return {
            matchId: c.$id,
            matchedAt: c.createdAt ?? DocumentSanitizer.toEpoch?.(c.$createdAt) ?? c.$createdAt,
            lastMessageAt: c.lastMessageAt ?? null,
            lastMessagePreview: c.lastMessagePreview ?? null,
            matchPercentage: matchDoc?.matchPercentage ?? null,
            userDetail,
            hasChat: !!c.lastMessageAt, // ✅ add flag
          };
        });

        // 7) Compute chat stats ✅
        const totalMatches = items.length;
        const withChatCount = items.filter(m => m.hasChat).length;
        const noChatCount = totalMatches - withChatCount;

        const withChatPercentage = totalMatches > 0 ? Math.round((withChatCount / totalMatches) * 100) : 0;
        const noChatPercentage   = 100 - withChatPercentage;

        // 8) Cursor
        const last = docs[docs.length - 1];
        const cursorNext = last ? last.$id : undefined;

        // 9) Return with stats ✅
        return res.json({
          statusCode: 200,
          success: true,
          data: {
            items,
            stats: {
              totalMatches,
              withChatCount,
              noChatCount,
              withChatPercentage,
              noChatPercentage,
            },
            pageInfo: { cursorNext, count: items.length },
          },
        }, 200);

      } catch (err) {
        logger.error(`handleFetchMatches`, err);
        error(`handleFetchMatches ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    }
  };
}