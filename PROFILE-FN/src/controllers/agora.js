import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleTokenSchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';

import agoraToken from 'agora-token';
const { RtcRole, RtcTokenBuilder, ChatTokenBuilder } = agoraToken;

export function makeAgoraController(client, log, error) {
  const logger = createLogger();
  const db = new Databases(client);

  return {

    
    /**
     * Appwrite Edge Function
     * Expects query/body:
     *  - type: "rtc" | "chat"
     *  - channel (for rtc)
     *  - uid (int or string)
     *  - role: "publisher" | "subscriber" (rtc)
     *  - ttl: seconds (optional)
     */
    /** POST /api/v1/token/generate */
    async handlePostAgora(req, res) {
      const payload = req.bodyJson ?? {};
      const validated = handleTokenSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }

      const appId = config.agora.appId;
      const appCert = config.agora.appCert;

      const type = payload.type || 'rtc';
      const ttl = parseInt(payload.ttl || process.env.AGORA_TOKEN_TTL || '3600', 10);
      const now = Math.floor(Date.now() / 1000);
      const expireAt = now + ttl;

    
      try {

        const userId = payload.userId;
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

        if (type === 'rtc') {
          const channel = payload.channel;
          const roleStr = (payload.role || 'publisher').toLowerCase();
          const role = roleStr === 'publisher' ? RtcRole.PUBLISHER : RtcRole.SUBSCRIBER;
    
          if (!channel) return res.json({ error: 'Missing channel' }, 400);
  
          const token = RtcTokenBuilder.buildTokenWithUid(
            appId,
            appCert,
            channel,
            userId,
            role,
            ttl
          );
    
          return res.json({ statusCode: 200, success: true, token, expireAt, type: 'rtc', channel, userId, role: roleStr }, 200);
        }

        if (type === 'chat') {

          const token  = ChatTokenBuilder.buildUserToken(appId, appCert, userId, ttl);
          return res.json({ statusCode: 200, success: true, token, expireAt, type: 'chat', uid: userId }, 200);
        }
    
        return res.json({ error: 'Unsupported type' }, 400);
      } catch (err) {
        logger.error(`handlePostAgora`, err);
        error(`handlePostAgora ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },
  };
}