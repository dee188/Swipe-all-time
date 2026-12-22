import { Databases, Account, ID, Query, Users, Permission, Role } from 'node-appwrite';
import { ErrorHelper } from '../utils/helpers/error.js';
import { createLogger } from '../utils/helpers/logger.js';
import { sendEmail, getEmailTemplate } from '../utils/helpers/mailer.js';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';
import { handleReportUserSchema } from '../utils/helpers/validation.js';
import { config } from '../config/env.js';

import agoraToken from 'agora-token';
const { RtcRole, RtcTokenBuilder, ChatTokenBuilder } = agoraToken;

export function makeChatsController(client, log, error) {
  const logger = createLogger();
  const users = new Users(client);
  const db = new Databases(client);

  return {

    /** POST /api/v1/chat/report-user */
    async handleReportUser(req, res) {
      const payload = req.bodyJson ?? {};
      const validated = handleReportUserSchema.safeParse(payload);
      if (!validated.success) {
        return ErrorHelper.zod(validated.error, res);
      }
    
      try {
        const { reporterId, reportedId, matchId, reason, details } = validated.data;
        if (reporterId === reportedId) {
          return res.json({ 
            statusCode: 400,
            statusMessage: "Bad request",
            error: "You cannot report yourself." 
          }, 400);
        }

        const matchDoc = await db.getDocument(
          config.db.id,
          config.db.collections.matches,
          matchId
        ).catch(() => null);

        if (!matchDoc || matchDoc.matchStatus !== "active") {
          return res.json({ 
            statusCode: 400,
            statusMessage: "Bad request",
            error: "No active match found between these users." 
          }, 400);
        }

        const { user1Id, user2Id } = matchDoc;
        const validMatch =
        (reporterId === user1Id && reportedId === user2Id) ||
        (reporterId === user2Id && reportedId === user1Id);

        if (!validMatch) {
          return res.json({ 
            statusCode: 400,
            statusMessage: "Bad request",
            error: "Reporter is not part of the specified match.." 
          }, 400);
        }

        const timestamp = Math.floor(Date.now() / 1000);
        const report = await db.createDocument(
          config.db.id,
          config.db.collections.reports,
          ID.unique(),
          {
            matchId,
            reporterId,
            reportedId,
            reason: reason,
            timestamp: timestamp,
            status : "opened",          // triage queue
          }
        );
    
        await db.updateDocument(
          config.db.id,
          config.db.collections.matches,
          matchId,
          {
            matchStatus: "blocked",
            unmatchTimestamp: timestamp,
            blockedBy: reporterId
          }
        );

        await users.updateStatus(reportedId, false)
        await this.callSendEmail({ userId: reporterId, type: 'reporter', userId2: reportedId, caseId: report.$id });
        await this.callSendEmail({ userId: reportedId, type: 'reported', userId2: reporterId, caseId: report.$id });
        
        return res.json({ statusCode: 200, success: true }, 200);
      } catch (err) {
        logger.error(`handleReportUser`, err);
        error(`handleReportUser ${JSON.stringify(err)}`);
        return ErrorHelper.handle(err, res);
      }
    },

    async callSendEmail({userId, type = 'reporter', userId2 = null, caseId}) { 
      const logoBase64 = 'PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSIxNTAiIGhlaWdodD0iNTAiPjwhLS0gU29tZSBzaW1wbGUgU1ZHIGNvbnRlbnQgLS0+PC9zdmc+';   
      const user = await db.getDocument(
        config.db.id,
        config.db.collections.profiles,
        userId
      ).catch(() => null);

      if (!user) return;

      const fullName = user.name.trim();
      const displayName = fullName.includes(' ') ? fullName.split(' ')[0] : fullName;

      const html = getEmailTemplate(type, {
        displayName,
        caseId
      });
    
      log(`html ${JSON.stringify(html)}`)
      const to = user.email;
      if (!to) return;
    
      const subject = 'Dispute & Complain - SWIPE';
      try {
        const result = await sendEmail({ to, subject, html });
        log('Email sent:', result.response);
      } catch (err) {
        log('Email error:', err);
      }
    }
  };
}