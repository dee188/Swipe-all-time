// authHandler.js
import { Client, Account } from 'node-appwrite';
import { userLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';

export function extractBearerToken(authHeader) {
  if (!authHeader) throw new Error('Missing Authorization header');
  const [scheme, token] = authHeader.split(' ');
  if (scheme.toLowerCase() !== 'bearer' || !token) {
    throw new Error('Malformed Authorization header');
  }
  return token;
}

export function authHandler(log, error) {
  return async (req, res, next) => {
    try {
      const header = req.headers.authorization || req.headers.Authorization;
      const token = extractBearerToken(header);

      const client = new Client()
        .setEndpoint(process.env.APPWRITE_FUNCTION_API_ENDPOINT)
        .setProject(process.env.APPWRITE_FUNCTION_PROJECT_ID)
        .setSession(token);

      // Optionally get user details
      const account = new Account(client);
      const me = await account.get();
      req.client          = client;  // ← reused by teamContext
      req.appwriteClient  = client;  // same, for clarity
      req.user = me;

      // --- check labels here ---
      if (!hasRequiredLabels(me, userLabels)) {
        return res.json({
          statusCode: 403,
          statusMessage: "forbidden",
          message: "forbidden",
        }, 403);
      }

    } catch (err) {
      log(`Auth error ${JSON.stringify(err)}`);
      return res.json({
        statusCode: 401,
        statusMessage: 'Unauthorized',
        message: err.message,
      }, 401);
    }
  };
}
