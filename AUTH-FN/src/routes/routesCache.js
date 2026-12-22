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
      method:  'GET',
      matcher: '/',
      handlerFactory: () => (req, res) =>
        res.json({ ok: true, ts: Date.now() }),
    },

    /* ---------- Index ---------- */
    {
      method:  'POST',
      matcher: '/api/v1/auth/send-otp',
      handlers: [sysMw],
      handlerFactory: ({ initCtrl }) => initCtrl.handleSendOtp.bind(initCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/auth/verify-otp',
      handlers: [sysMw],
      handlerFactory: ({ initCtrl }) => initCtrl.handleVerifyOtp.bind(initCtrl),
    },
    {
      method:  'GET',
      matcher: '/api/v1/auth/list-otp',
      handlers: [sysMw],
      handlerFactory: ({ initCtrl }) => initCtrl.handleListOtp.bind(initCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/auth/forget-password',
      handlers: [sysMw],
      handlerFactory: ({ initCtrl }) => initCtrl.handleForgetPassword.bind(initCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/auth/reset-password',
      handlers: [sysMw],
      handlerFactory: ({ initCtrl }) => initCtrl.handleResetPassword.bind(initCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/auth/create-account',
      handlers: [sysMw],
      handlerFactory: ({ initCtrl }) => initCtrl.handleCreateAcoount.bind(initCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/auth/update-email',
      handlers: [authMw],
      handlerFactory: ({ initCtrl }) => initCtrl.handleUpdateEmail.bind(initCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/auth/update-location',
      handlers: [authMw],
      handlerFactory: ({ initCtrl }) => initCtrl.handleUpdateLocation.bind(initCtrl),
    },

    /* ---------- Login ---------- */
    {
      method:  'POST',
      matcher: '/api/v1/auth/sys-login',
      handlerFactory: ({ initCtrl }) => initCtrl.handleSysLogin.bind(initCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/auth/user-login',
      handlerFactory: ({ initCtrl }) => initCtrl.handleUserLogin.bind(initCtrl),
    },

    /* ---------- Onboarding ---------- */
    {
      method:  'POST',
      matcher: '/api/v1/onboarding/update-name',
      handlers: [authMw],
      handlerFactory: ({ onboardingCtrl }) => onboardingCtrl.handleUpdateName.bind(onboardingCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/onboarding/update-dob',
      handlers: [authMw],
      handlerFactory: ({ onboardingCtrl }) => onboardingCtrl.handleUpdateDob.bind(onboardingCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/onboarding/update-hoe',
      handlers: [authMw],
      handlerFactory: ({ onboardingCtrl }) => onboardingCtrl.handleUpdateHOE.bind(onboardingCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/onboarding/update-ethnicity',
      handlers: [authMw],
      handlerFactory: ({ onboardingCtrl }) => onboardingCtrl.handleUpdateEthnicity.bind(onboardingCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/onboarding/update-gender',
      handlers: [authMw],
      handlerFactory: ({ onboardingCtrl }) => onboardingCtrl.handleUpdateGender.bind(onboardingCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/onboarding/update-gender-preference',
      handlers: [authMw],
      handlerFactory: ({ onboardingCtrl }) => onboardingCtrl.handleUpdateGenderPreference.bind(onboardingCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/onboarding/update-religion',
      handlers: [authMw],
      handlerFactory: ({ onboardingCtrl }) => onboardingCtrl.handleUpdateReligion.bind(onboardingCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/onboarding/update-sd',
      handlers: [authMw],
      handlerFactory: ({ onboardingCtrl }) => onboardingCtrl.handleUpdateSmoking.bind(onboardingCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/onboarding/update-relationship-intention',
      handlers: [authMw],
      handlerFactory: ({ onboardingCtrl }) => onboardingCtrl.handleUpdateRelationshipIntention.bind(onboardingCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/onboarding/update-interest',
      handlers: [authMw],
      handlerFactory: ({ onboardingCtrl }) => onboardingCtrl.handleUpdateInterest.bind(onboardingCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/onboarding/update-ard',
      handlers: [authMw],
      handlerFactory: ({ onboardingCtrl }) => onboardingCtrl.handleUpdateAgeRangeDistance.bind(onboardingCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/onboarding/update-bio',
      handlers: [authMw],
      handlerFactory: ({ onboardingCtrl }) => onboardingCtrl.handleUpdateBio.bind(onboardingCtrl),
    },


    /* ---------- Profile ---------- */
    {
      method:  'GET',
      matcher: '/api/v1/profile',
      handlers: [authMw],
      handlerFactory: ({ profileCtrl }) => profileCtrl.handleGetProfile.bind(profileCtrl),
    },
    {
      method:  'PATCH',
      matcher: '/api/v1/profile',
      handlers: [authMw],
      handlerFactory: ({ profileCtrl }) => profileCtrl.handleUpdateProfile.bind(profileCtrl),
    },
    {
      method:  'PATCH',
      matcher: '/api/v1/profile/bio',
      handlers: [authMw],
      handlerFactory: ({ profileCtrl }) => profileCtrl.handleUpdateBio.bind(profileCtrl),
    },
    {
      method:  'PATCH',
      matcher: '/api/v1/profile/location',
      handlers: [authMw],
      handlerFactory: ({ profileCtrl }) => profileCtrl.handleUpdateLocation.bind(profileCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/profile/change-password',
      handlers: [authMw],
      handlerFactory: ({ profileCtrl }) => profileCtrl.handleChangePassword.bind(profileCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/profile/delete-account',
      handlers: [authMw],
      handlerFactory: ({ profileCtrl }) => profileCtrl.handleDeleteAccount.bind(profileCtrl),
    },

    /* ---------- Prompts ---------- */
    {
      method:  'GET',
      matcher: '/api/v1/prompts',
      handlers: [authMw],
      handlerFactory: ({ promptsCtrl }) => promptsCtrl.handleFetchPrompts.bind(promptsCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/prompts',
      handlers: [authMw],
      handlerFactory: ({ promptsCtrl }) => promptsCtrl.handleCreatePrompts.bind(promptsCtrl),
    },
    {
      method:  'PATCH',
      matcher: '/api/v1/prompts',
      handlers: [authMw],
      handlerFactory: ({ promptsCtrl }) => promptsCtrl.handleUpdatePrompts.bind(promptsCtrl),
    },
    {
      method:  'DELETE',
      matcher: '/api/v1/prompts',
      handlers: [authMw],
      handlerFactory: ({ promptsCtrl }) => promptsCtrl.handleDeletePrompts.bind(promptsCtrl),
    },

    /* ---------- Images ---------- */
    {
      method:  'GET',
      matcher: '/api/v1/images',
      handlers: [authMw],
      handlerFactory: ({ imagesCtrl }) => imagesCtrl.handleFetchImages.bind(imagesCtrl),
    },
    {
      method:  'POST',
      matcher: '/api/v1/images',
      handlers: [authMw],
      handlerFactory: ({ imagesCtrl }) => imagesCtrl.handleCreateImages.bind(imagesCtrl),
    },
    {
      method:  'PATCH',
      matcher: '/api/v1/images',
      handlers: [authMw],
      handlerFactory: ({ imagesCtrl }) => imagesCtrl.handleUpdateImages.bind(imagesCtrl),
    },
    {
      method:  'DELETE',
      matcher: '/api/v1/images',
      handlers: [authMw],
      handlerFactory: ({ imagesCtrl }) => imagesCtrl.handleDeleteImages.bind(imagesCtrl),
    },

    /* ---------- Preference ---------- */
    {
      method:  'GET',
      matcher: '/api/v1/preferences',
      handlers: [authMw],
      handlerFactory: ({ preferenceCtrl }) => preferenceCtrl.handleFetchPreferences.bind(preferenceCtrl),
    },
    {
      method:  'PATCH',
      matcher: '/api/v1/preferences',
      handlers: [authMw],
      handlerFactory: ({ preferenceCtrl }) => preferenceCtrl.handleUpdatePreferences.bind(preferenceCtrl),
    },

    /* ---------- Settings ---------- */
    {
      method:  'GET',
      matcher: '/api/v1/settings',
      handlers: [authMw],
      handlerFactory: ({ settingsCtrl }) => settingsCtrl.handleFetchSettings.bind(settingsCtrl),
    },
    {
      method:  'PATCH',
      matcher: '/api/v1/settings',
      handlers: [authMw],
      handlerFactory: ({ settingsCtrl }) => settingsCtrl.handleUpdateSettings.bind(settingsCtrl),
    },
  ];

  return ROUTE_FACTORIES;
}
