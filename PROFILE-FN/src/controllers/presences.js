import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { PineconeService } from '../services/pineconeService.js'
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleOffPresencesSchema, handleOnDeliverySchema, handleOnPresencesSchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';


export function makePresencesController(client, log, error) {
  const logger = createLogger();
  const db = new Databases(client);
  const pineconeService = new PineconeService(client);

  return {

    /** POST /api/v1/presences/on */
    async handleOnEntry(req, res) {
      const payload = req.bodyJson;
      const validated = handleOnPresencesSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const currentUser = req.user;
      const { userId, conversationId } = payload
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
      
      const mode = String(payload.mode ?? "ping")
      const ttlMs = payload.ttlMs ?? 120000

      if (mode === "ping") {
        const now = Date.now();

        const data = {
          userId,
          conversationId,
          lastSeen: now,
          expiresAt: now + ttlMs,
        };

        try {
          await db.updateDocument(config.db.id, config.db.collections.presences, userId, data);
        } catch {
          await db.createDocument(config.db.id, config.db.collections.presences, userId, data);
        }
        return res.json({ statusCode: 200, success: true}, 200);
      }

      return res.json({
        statusCode: 400,
        statusMessage: "bad_request",
        error: "invalid query"
      }, 400);
    },

    /** POST /api/v1/presences/off */
    async handleOnExit(req, res) {
      const payload = req.bodyJson;
      const validated = handleOffPresencesSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const { userId } = payload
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

      const mode = String(payload.mode ?? "cleanup")

      const now = Date.now();
      const expiredFilter = [Query.lessThan("expiresAt", now)];

      if (mode === "cleanupAll") {
        await db.deleteDocuments(
          config.db.id,
          config.db.collections.presences,
          expiredFilter
        );

        return res.json({ statusCode: 200, success: true}, 200);
      }

      if (mode === "cleanup") {
        await db.updateDocument(
          config.db.id,
          config.db.collections.presences,
          userId,
          {
            lastSeen: now,
            conversationId: null,
            expiresAt: now + 120000
          }
        ).catch(() => {});

        return res.json({ statusCode: 200, success: true}, 200);
      }

      return res.json({
        statusCode: 400,
        statusMessage: "bad_request",
        error: "invalid query"
      }, 400);
    },

    async handleOnDeliveryStatus(req, res) {
      const payload = req.bodyJson;
      const validated = handleOnDeliverySchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const currentUser = req.user;
      const { userId, messageId, conversationId } = payload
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

      const conversations = await db.getDocument(
        config.db.id,
        config.db.collections.conversations,
        conversationId
      )

      const exists = conversations.userIds.includes(userId)
      if(!exists) {
        return res.json({ 
          statusCode: 403,
          statusMessage: "Forbidden",
          error: "You are not allowed"
        }, 403);
      }

      const message = await db.getDocument(
        config.db.id,
        config.db.collections.messages,
        messageId
      )

      const current = Array.isArray(message.readBy) ? message.readBy : [];
      const next = Array.from(new Set([...current, userId]));
      await db.updateDocument(config.db.id, config.db.collections.messages, messageId, { readBy: next });

      return res.json({ statusCode: 200, success: true}, 200);
    }
  };
}