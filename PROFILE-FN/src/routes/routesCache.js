/**
 * Route blueprints that never change once the container is warm.
 * Each object contains:
 *   • method
 *   • matcher
 *   • (optional)  handlers   – static middle-wares
 *   • handlerFactory(deps)   – returns the real handler, bound to fresh controllers
 *
 *  NOTE: nothing inside handlerFactory should depend on req/res
 *        – it only closes over the per-request controllers passed in `deps`.
 */

import { sysHandler }    from '../middleware/sysHandler.js';
import { authHandler }   from '../middleware/authHandler.js';
import { teamContext }   from '../middleware/teamContext.js';

let ROUTE_FACTORIES;   // survives as long as the function instance is warm

export function getRouteFactories(log, error) {
  if (ROUTE_FACTORIES) return ROUTE_FACTORIES;  // warm invocation – reuse

  /* -------- static, once-per-cold-start initialisation -------- */
  const sysMw  = sysHandler(log, error);
  const authMw = authHandler(log, error);
  const teamMw = teamContext(log, error);

  ROUTE_FACTORIES = [

    /* ---------- Health ---------- */
    {
      method:  'POST',
      matcher: '/',
      handlerFactory: ({ initsCtrl }) => initsCtrl.handleIndex.bind(initsCtrl),
    },

    /* ---------- Device ---------- */
    {
      method:  'GET',
      matcher: '/api/v1/device',
      handlers: [authMw],
      handlerFactory: ({ devicesCtrl }) => devicesCtrl.handleGetDevice.bind(devicesCtrl),
    },
    {
      method:  'PATCH',
      matcher: '/api/v1/device',
      handlers: [authMw],
      handlerFactory: ({ devicesCtrl }) => devicesCtrl.handleRegisterDevice.bind(devicesCtrl),
    },

    /* ---------- Notification ---------- */
    {
      method:  'GET',
      matcher: '/api/v1/logs',
      handlers: [authMw],
      handlerFactory: ({ notificationCtrl }) => notificationCtrl.handleFetchLogs.bind(notificationCtrl),
    },
    {
      method:  'PATCH',
      matcher: '/api/v1/logs',
      handlers: [authMw],
      handlerFactory: ({ notificationCtrl }) => notificationCtrl.handleUpdateLogs.bind(notificationCtrl),
    },

    /* ---------- Events ---------- */
    {
      method:  'GET',
      matcher: '/api/v1/events/search',
      handlers: [authMw],
      handlerFactory: ({ eventsCtrl }) => eventsCtrl.handleSearchEvents.bind(eventsCtrl),
    },
    {
      method:  'GET',
      matcher: '/api/v1/events',
      handlers: [authMw],
      handlerFactory: ({ eventsCtrl }) => eventsCtrl.handleFetchEvents.bind(eventsCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/events',
      handlers: [authMw],
      handlerFactory: ({ eventsCtrl }) => eventsCtrl.handleCreateEvents.bind(eventsCtrl),
    },
    {
      method:  'PATCH',
      matcher: '/api/v1/events',
      handlers: [authMw],
      handlerFactory: ({ eventsCtrl }) => eventsCtrl.handleUpdateEvents.bind(eventsCtrl),
    },
    {
      method:  'DELETE',
      matcher: '/api/v1/events',
      handlers: [authMw],
      handlerFactory: ({ eventsCtrl }) => eventsCtrl.handleDeleteEvents.bind(eventsCtrl),
    },

    /* ---------- Event Members ---------- */
    {
      method:  'GET',
      matcher: '/api/v1/events/members',
      handlers: [authMw],
      handlerFactory: ({ eventsMembersCtrl }) => eventsMembersCtrl.handleFetchEventsMembers.bind(eventsMembersCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/events/join',
      handlers: [authMw],
      handlerFactory: ({ eventsMembersCtrl }) => eventsMembersCtrl.handleJoinEvents.bind(eventsMembersCtrl),
    },
    {
      method:  'GET',
      matcher: '/api/v1/events/calendar',
      handlers: [authMw],
      handlerFactory: ({ eventsMembersCtrl }) => eventsMembersCtrl.handleCalenderEvents.bind(eventsMembersCtrl),
    },


    /* ---------- Goals ---------- */
    {
      method:  'GET',
      matcher: '/api/v1/goals/search',
      handlers: [authMw],
      handlerFactory: ({ goalsCtrl }) => goalsCtrl.handleSearchGoals.bind(goalsCtrl),
    },
    {
      method:  'GET',
      matcher: '/api/v1/goals',
      handlers: [authMw],
      handlerFactory: ({ goalsCtrl }) => goalsCtrl.handleFetchGoals.bind(goalsCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/goals',
      handlers: [authMw],
      handlerFactory: ({ goalsCtrl }) => goalsCtrl.handleCreateGoals.bind(goalsCtrl),
    },
    {
      method:  'GET',
      matcher: '/api/v1/goals/:id',
      handlers: [],
      handlerFactory: ({ goalsCtrl }) => goalsCtrl.handleGetGoal.bind(goalsCtrl),
    },
    {
      method:  'PATCH',
      matcher: '/api/v1/goals',
      handlers: [authMw],
      handlerFactory: ({ goalsCtrl }) => goalsCtrl.handleUpdateGoals.bind(goalsCtrl),
    },
    {
      method:  'DELETE',
      matcher: '/api/v1/goals',
      handlers: [authMw],
      handlerFactory: ({ goalsCtrl }) => goalsCtrl.handleDeleteGoals.bind(goalsCtrl),
    },


    /* ---------- Agora ---------- */
    {
      method:  'POST',
      matcher: '/api/v1/token/generate',
      handlers: [authMw],
      handlerFactory: ({ agoraCtrl }) => agoraCtrl.handlePostAgora.bind(agoraCtrl),
    },

    /* ---------- Presences ---------- */
    {
      method:  'POST',
      matcher: '/api/v1/presences/on',
      handlers: [authMw],
      handlerFactory: ({ presencesCtrl }) => presencesCtrl.handleOnEntry.bind(presencesCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/presences/off',
      handlers: [authMw],
      handlerFactory: ({ presencesCtrl }) => presencesCtrl.handleOnExit.bind(presencesCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/delivery/read',
      handlers: [authMw],
      handlerFactory: ({ presencesCtrl }) => presencesCtrl.handleOnDeliveryStatus.bind(presencesCtrl),
    },

    /* ---------- Goals Member ---------- */
    {
      method:  'GET',
      matcher: '/api/v1/goals/members',
      handlers: [authMw],
      handlerFactory: ({ goalsMembersCtrl }) => goalsMembersCtrl.handleFetchGoalsMembers.bind(goalsMembersCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/goals/join',
      handlers: [authMw],
      handlerFactory: ({ goalsMembersCtrl }) => goalsMembersCtrl.handleJoinGoals.bind(goalsMembersCtrl),
    },

    /* ---------- Home Explorer ---------- */
    {
      method:  'GET',
      matcher: '/api/v1/explore',
      handlers: [authMw],
      handlerFactory: ({ initsCtrl }) => initsCtrl.handleExplore.bind(initsCtrl),
    },

    /* ---------- MATCHES ---------- */
    {
      method:  'GET',
      matcher: '/api/v1/matches',
      handlers: [authMw],
      handlerFactory: ({ matchesCtrl }) => matchesCtrl.handleFetchMatches.bind(matchesCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/like',
      handlers: [authMw],
      handlerFactory: ({ matchesCtrl }) => matchesCtrl.handleCreateMatches.bind(matchesCtrl),
    },
    {
      method:  'GET',
      matcher: '/api/v1/conversations',
      handlers: [authMw],
      handlerFactory: ({ matchesCtrl }) => matchesCtrl.handleFetchConversations.bind(matchesCtrl),
    },
    {
      method:  'GET',
      matcher: '/api/v1/message',
      handlers: [authMw],
      handlerFactory: ({ matchesCtrl }) => matchesCtrl.handleGetMessage.bind(matchesCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/message',
      handlers: [authMw],
      handlerFactory: ({ matchesCtrl }) => matchesCtrl.handleSendMessage.bind(matchesCtrl),
    },
    {
      method:  'GET',
      matcher: '/api/v1/stats/:id/chat',
      handlers: [authMw],
      handlerFactory: ({ matchesCtrl }) => matchesCtrl.handleStatsWithChatFlag.bind(matchesCtrl),
    },

    /* ---------- Reviews ---------- */
    {
      method:  'GET',
      matcher: '/api/v1/reviews',
      handlers: [authMw],
      handlerFactory: ({ reviewsCtrl }) => reviewsCtrl.handleFetchReviews.bind(reviewsCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/reviews',
      handlers: [authMw],
      handlerFactory: ({ reviewsCtrl }) => reviewsCtrl.handleCreateReviews.bind(reviewsCtrl),
    },
    {
      method:  'PATCH',
      matcher: '/api/v1/reviews',
      handlers: [authMw],
      handlerFactory: ({ reviewsCtrl }) => reviewsCtrl.handleUpdateReviews.bind(reviewsCtrl),
    },

    /* ---------- Therapists ---------- */
    {
      method:  'GET',
      matcher: '/api/v1/therapists/:id/consultations',
      handlers: [authMw],
      handlerFactory: ({ therapistsCtrl }) => therapistsCtrl.handleBookListTherapist.bind(therapistsCtrl),
    },
    {
      method:  'GET',
      matcher: '/api/v1/therapists/discover',
      handlers: [authMw],
      handlerFactory: ({ therapistsCtrl }) => therapistsCtrl.handleListTherapistsWithNextSlot.bind(therapistsCtrl),
    },
    {
      method:  'GET',
      matcher: '/api/v1/therapists/:id',
      handlers: [authMw],
      handlerFactory: ({ therapistsCtrl }) => therapistsCtrl.handleGetTherapist.bind(therapistsCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/therapists',
      handlers: [authMw],
      handlerFactory: ({ therapistsCtrl }) => therapistsCtrl.handleCreateTherapist.bind(therapistsCtrl),
    },
    {
      method:  'PATCH',
      matcher: '/api/v1/therapists/:id',
      handlers: [authMw],
      handlerFactory: ({ therapistsCtrl }) => therapistsCtrl.handleUpdateTherapist.bind(therapistsCtrl),
    },
    {
      method:  'DELETE',
      matcher: '/api/v1/therapists/:id',
      handlers: [authMw],
      handlerFactory: ({ therapistsCtrl }) => therapistsCtrl.handleDeleteTherapist.bind(therapistsCtrl),
    },
    {
      method:  'PATCH',
      matcher: '/api/v1/therapists/:id/activate',
      handlers: [authMw],
      handlerFactory: ({ therapistsCtrl }) => therapistsCtrl.handleActivateTherapist.bind(therapistsCtrl),
    },
    {
      method:  'GET',
      matcher: '/api/v1/therapists/:id/offers',
      handlers: [authMw],
      handlerFactory: ({ therapistsCtrl }) => therapistsCtrl.handleListOffers.bind(therapistsCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/therapists/:id/offers',
      handlers: [authMw],
      handlerFactory: ({ therapistsCtrl }) => therapistsCtrl.handleCreateOffer.bind(therapistsCtrl),
    },
    {
      method:  'PATCH',
      matcher: '/api/v1/offers/:offerId',
      handlers: [authMw],
      handlerFactory: ({ therapistsCtrl }) => therapistsCtrl.handleUpdateOffer.bind(therapistsCtrl),
    },
    {
      method:  'DELETE',
      matcher: '/api/v1/offers/:offerId',
      handlers: [authMw],
      handlerFactory: ({ therapistsCtrl }) => therapistsCtrl.handleDeleteOffer.bind(therapistsCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/therapists/:id/book',
      handlers: [authMw],
      handlerFactory: ({ therapistsCtrl }) => therapistsCtrl.handleBookTherapist.bind(therapistsCtrl),
    },
    
    /* ---------- Stories ---------- */
    {
      method:  'GET',
      matcher: '/api/v1/stories/me',
      handlers: [authMw],
      handlerFactory: ({ storiesCtrl }) => storiesCtrl.handleGetMyStories.bind(storiesCtrl),
    },
    {
      method:  'GET',
      matcher: '/api/v1/stories',
      handlers: [authMw],
      handlerFactory: ({ storiesCtrl }) => storiesCtrl.handleGetStories.bind(storiesCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/stories',
      handlers: [authMw],
      handlerFactory: ({ storiesCtrl }) => storiesCtrl.handleCreateStory.bind(storiesCtrl),
    },
    {
      method:  'DELETE',
      matcher: '/api/v1/stories',
      handlers: [authMw],
      handlerFactory: ({ storiesCtrl }) => storiesCtrl.handleDeleteStory.bind(storiesCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/stories/:storyId/view',
      handlers: [authMw],
      handlerFactory: ({ storiesCtrl }) => storiesCtrl.handleViewStory.bind(storiesCtrl),
    },
    {
      method:  'GET',
      matcher: '/api/v1/stories/:storyId/viewers',
      handlers: [authMw],
      handlerFactory: ({ storiesCtrl }) => storiesCtrl.handleListStoryViewers.bind(storiesCtrl),
    },
    {
      method:  'GET',
      matcher: '/api/v1/blogs',
      handlers: [authMw],
      handlerFactory: ({ blogsCtrl }) => blogsCtrl.handleFetchBlogs.bind(blogsCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/chat/report-user',
      handlers: [authMw],
      handlerFactory: ({ chatsCtrl }) => chatsCtrl.handleReportUser.bind(chatsCtrl),
    },
  ];

  return ROUTE_FACTORIES;
}
