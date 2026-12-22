// teamContext.js
import { Teams, Databases } from 'node-appwrite';

const DB_ID                 = process.env.DB_ID;
const PROFILE_COLLECTION_ID = process.env.PROFILE_COLLECTION_ID;

/**
 * Resolves the caller’s active team, verifies membership, and
 * attaches { id, role, membership } to req.team.
 *
 * Order: must run **after** authHandler (so req.user is set).
 */
export function teamContext(log, error) {
  return async (req, res /* next not needed – see router */) => {
    try {
      /* 1️⃣  Which team are we talking about? */
      let teamId =
        req.headers['x-team-id'] ||
        req.headers['x-team']   ||
        null;

      /* 2️⃣  Fallback to “currentTeamId” on the profile doc */
      if (!teamId) {
        const client = req.appwriteClient ?? req.client;         // set by authHandler (see § 2)
        const db     = new Databases(client);
        const profile = await db.getDocument(
          DB_ID,
          PROFILE_COLLECTION_ID,
          req.user.$id
        ).catch(() => null);

        teamId = profile?.currentTeamId ?? null;
      }

      if (!teamId) {
        return res.json({ statusCode: 400, message: 'No team context provided' }, 400);
      }

      /* 3️⃣  Confirm the caller is a member */
      const client = req.appwriteClient ?? req.client;
      const teams  = new Teams(client);

      // NB listMemberships is cheaper than getMembership per user
      const list   = await teams.listMemberships(teamId);
      const myself = list.memberships.find(m => m.userId === req.user.$id);

      if (!myself || myself.invited) {
        return res.json({ statusCode: 403, message: 'Not a member of this team' }, 403);
      }

      /* 4️⃣  Expose the membership */
      req.team = {
        id:   teamId,
        role: myself.roles[0],  // owner/admin/editor – single-role model
        membership: myself
      };

      /* Just return → router keeps flowing (see matcher loop) */
    } catch (err) {
      error('teamContext', err);
      return res.json({ statusCode: 500, message: 'Failed to resolve team context' }, 500);
    }
  };
}
