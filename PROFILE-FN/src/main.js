import { initAppwriteClient }  from './appwrite.js';
import { routeRequest }        from './routes/index.js';           // only the router, not configureRoutes
import { getRouteFactories }   from './routes/routesCache.js';

import { makeInitController }     from './controllers/init.js';
import { makeAgoraController }     from './controllers/agora.js';
import { makeGoalsController }     from './controllers/goals.js';
import { makeChatsController }     from './controllers/chats.js';
import { makeBlogsController }     from './controllers/blogs.js';
import { makeEventsController }     from './controllers/events.js';
import { makeDevicesController }     from './controllers/devices.js';
import { makeReviewsController }     from './controllers/reviews.js';
import { makeStoriesController }     from './controllers/stories.js';
import { makePresencesController }     from './controllers/presences.js';
import { makeTherapistsController }     from './controllers/therapists.js';
import { makeChatMatchingController }     from './controllers/matches.js';
import { makeGoalsMembersController }     from './controllers/goalsMembers.js';
import { makeNotificationController }     from './controllers/notifications.js';
import { makeEventsMembersController }     from './controllers/eventsMembers.js';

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
    const initsCtrl = makeInitController(client, log, error);
    const agoraCtrl = makeAgoraController(client, log, error);
    const blogsCtrl = makeBlogsController(client, log, error);
    const goalsCtrl = makeGoalsController(client, log, error);
    const chatsCtrl = makeChatsController(client, log, error);
    const eventsCtrl = makeEventsController(client, log, error);
    const devicesCtrl = makeDevicesController(client, log, error);
    const reviewsCtrl = makeReviewsController(client, log, error);
    const storiesCtrl = makeStoriesController(client, log, error);
    const presencesCtrl = makePresencesController(client, log, error);
    const matchesCtrl = makeChatMatchingController(client, log, error);
    const therapistsCtrl = makeTherapistsController(client, log, error);
    const notificationCtrl = makeNotificationController(client, log, error);
    const goalsMembersCtrl = makeGoalsMembersController(client, log, error);
    const eventsMembersCtrl = makeEventsMembersController(client, log, error);

    /* 4️⃣  Get the cached blueprints & turn them into real routes */
    const routeFactories = getRouteFactories(log, error);

    const routes = routeFactories.map(r => ({
      method:   r.method,
      matcher:  r.matcher,
      handlers: r.handlers,                       // may be undefined
      handler : r.handlerFactory({
        initsCtrl,
        goalsCtrl,
        blogsCtrl,
        chatsCtrl,
        agoraCtrl,
        eventsCtrl,
        reviewsCtrl,
        storiesCtrl,
        devicesCtrl,
        matchesCtrl,
        presencesCtrl,
        therapistsCtrl,
        notificationCtrl,
        goalsMembersCtrl,
        eventsMembersCtrl,
      }),
    }));

    /* 5️⃣  Dispatch */
    return await routeRequest(req, res, routes);

  } catch (err) {
    error('Unhandled error:', err);
    return res.json(createErrorResponse(err), 500);
  }
}
