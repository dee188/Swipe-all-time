// functionHandler.js
import { Client, Account } from 'node-appwrite';
import { ErrorHelper } from '../utils/helpers/error.js';
import { sysLabels, hasRequiredLabels } from '../utils/helpers/permissions.js';

export function extractBearerToken(authHeader) {
  if (!authHeader) throw new Error('Missing Sys header');
  const [scheme, token] = authHeader.split(' ');
  if (scheme.toLowerCase() !== 'bearer' || !token) {
    throw new Error('Malformed Sys header');
  }
  return token;
}

export function sysHandler(log, error) {
  return async (req, res, next) => {
    try {
      const header = req.headers.sys || req.headers.Sys;
      const token = extractBearerToken(header);

      log(`token ${JSON.stringify(token)}`);

      const client = new Client()
        .setEndpoint(process.env.APPWRITE_FUNCTION_API_ENDPOINT)
        .setProject(process.env.APPWRITE_FUNCTION_PROJECT_ID)
        .setSession(token);

      // Optionally get user details
      const account = new Account(client);
      const user = await account.get();

      // --- check labels here ---
      if (!hasRequiredLabels(user, sysLabels)) {
        return res.json({
          statusCode: 403,
          statusMessage: "forbidden",
          message: "forbidden",
        }, 403);
      }

    } catch (err) {
      log(`Sys error ${JSON.stringify(err)}`);
      return ErrorHelper.handle(err, res);
    }
  };
}
