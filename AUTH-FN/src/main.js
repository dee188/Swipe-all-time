import { initAppwriteClient }  from './appwrite.js';
import { routeRequest }        from './routes/index.js';           // only the router, not configureRoutes
import { getRouteFactories }   from './routes/routesCache.js';

import { makeInitController }     from './controllers/init.js';
import { makeImagesController }     from './controllers/images.js';
import { makePromptsController }     from './controllers/prompts.js';
import { makeProfileController }     from './controllers/profile.js';
import { makeSettingsController }     from './controllers/settings.js';
import { makeOnboardingController }     from './controllers/onboarding.js';
import { makePreferenceController }     from './controllers/preference.js';

import {
  handleCors,
  normalizeRequest,
  createErrorResponse
} from './middleware/requestHandler.js';
import { validateEnv } from './config/env.js';

export default async function ({ req, res, log, error }) {
  try {

    /* 1️⃣  One-time sanity check */
    validateEnv();

    /* 2️⃣  Handle OPTIONS early */
    const maybeCors = handleCors(req, res);
    if (maybeCors) return maybeCors;

    /* 3️⃣  Prepare per-request objects */
    const client = initAppwriteClient(req);

    // Log request details
    log(`Request headers: ${JSON.stringify(req.headers)}`);
    log(`Request method: ${req.method}`);
    log(`Request query: ${JSON.stringify(req.query) || {}}`);
    log(`Request URL: ${req.url}`);

    req = normalizeRequest(req);
    log(`Normalized URL: ${req.url}`);
    log(`Normalized Query: ${JSON.stringify(req.query) || {}}`);

    /* 4️⃣  Controller */
    const initCtrl = makeInitController(client, log, error);
    const imagesCtrl = makeImagesController(client, log, error);
    const promptsCtrl = makePromptsController(client, log, error);
    const profileCtrl = makeProfileController(client, log, error);
    const settingsCtrl = makeSettingsController(client, log, error);
    const onboardingCtrl = makeOnboardingController(client, log, error);
    const preferenceCtrl = makePreferenceController(client, log, error);

    /* 4️⃣  Get the cached blueprints & turn them into real routes */
    const routeFactories = getRouteFactories(log, error);

    const routes = routeFactories.map(r => ({
      method:   r.method,
      matcher:  r.matcher,
      handlers: r.handlers,                       // may be undefined
      handler : r.handlerFactory({
        initCtrl,
        imagesCtrl,
        promptsCtrl,
        profileCtrl,
        settingsCtrl,
        onboardingCtrl,
        preferenceCtrl,
      }),
    }));

    /* 5️⃣  Dispatch */
    return await routeRequest(req, res, routes);

  } catch (err) {
    error('Unhandled error:', err);
    return res.json(createErrorResponse(err), 500);
  }
}
