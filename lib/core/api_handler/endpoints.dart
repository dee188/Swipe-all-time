class Endpoints {
  static const String supportEmail = 'support@soulswipe.co.uk';
  static const String baseUrl = 'https://sva.soulswipe.co.uk/api/v1';

  static const appWriteUrl = 'https://fra.cloud.appwrite.io/v1';
  static const appwriteSocket = 'wss://fra.cloud.appwrite.io/v1';
  static const String storageUrl = '$appWriteUrl/storage';
  static const String homeGoalUrl = 'https://svb.soulswipe.co.uk/api/v1';

  static const String privacyUrl = '$baseUrl/privacy';
  static const String socialUrl = '$baseUrl/social';

  // static const String statusUrl =
  //     'http://67962fdb7f7611a833e2.soulswipe.co.uk/api/v1/';

  // static const String countryUrl =
  //     'https://67962e5b7a9ab3cb79cc.soulswipe.co.uk/api/v1/cities';
  // static const String categoriesUrl =
  //     'https://67962e5b7a9ab3cb79cc.soulswipe.co.uk/api/v1/categories';

  // Authentication Endpoints
  static const String sysAuth = '$baseUrl/auth/sys-login';
  static const String login = '$baseUrl/auth/user-login';
  static const String oAuth = '$baseUrl/auth/verify-session';
  static const String createAccount = '$baseUrl/auth/create-account';
  static const String sendOtp = '$baseUrl/auth/send-otp';
  static const String verifyOtp = '$baseUrl/auth/verify-otp';
  static const String getOtp = '$baseUrl/auth/list-otp';
  static const String updateEmail = '$baseUrl/auth/update-email';
  static const String updateLocation = '$baseUrl/auth/update-location';

  // Onboarding Endpoints
  static const String updateName = '$baseUrl/onboarding/update-name';
  static const String updateDob = '$baseUrl/onboarding/update-dob';
  static const String updateHoe = '$baseUrl/onboarding/update-hoe';
  static const String updateGender = '$baseUrl/onboarding/update-gender';
  static const String uploadImage = '$baseUrl/bucket';
  static const String updateGenderPreference =
      '$baseUrl/onboarding/update-gender-preference';
  static const String updateReligion = '$baseUrl/onboarding/update-religion';
  static const String updatedEthnicity = '$baseUrl/onboarding/update-ethnicity';
  static const String updateSd = '$baseUrl/onboarding/update-sd';
  static const String updateRelatnshpRetention =
      '$baseUrl/onboarding/update-relationship-intention';
  static const String updateInterest = '$baseUrl/onboarding/update-interest';
  static const String updateAgeRangeDistance = '$baseUrl/onboarding/update-ard';
  static const String updateBio = '$baseUrl/onboarding/update-bio';

  // Reset Password Endpoints
  static const String forgotPassword = '$baseUrl/auth/forget-password';
  static const String sendResetPassword = '$baseUrl/auth/reset-password';
  static const String verifyResetPassword =
      '$baseUrl/auth/verify-reset-password';
  static const String confirmResetPassword =
      '$baseUrl/auth/confirm-reset-password';

  // Image Endpoint
  static const String imagesEndpoint = '$baseUrl/images';

  // Audio Endpoints
  static const String audioEndpoint = '$baseUrl/audios';

  // Prompts Endpoint
  static const String promptsEndpoint = '$baseUrl/prompts';

  // Home Feed Endpoint
  static const String homeFeedEndpoint = '$homeGoalUrl/explore';

  // Notification Endpoint
  static const String deviceEndpoint = '$homeGoalUrl/device';
  static const String notificationEndpoint = '$homeGoalUrl/logs';

  // Therapist Endpoint
  static const String therapistsEndpoint = '$homeGoalUrl/therapists';
  static const String getTherapistData = '$homeGoalUrl/therapists/therapistId';
  static const String therapistsDiscover = '$homeGoalUrl/therapists/discover';
  static const String bookTherapists =
      '$homeGoalUrl/therapists/therapistId/book';
  static const String therapistsGoLive =
      '$homeGoalUrl/therapists/therapistId/activate';
  static const String therapistsConsultation =
      '$homeGoalUrl/therapists/therapistId/consultations';
  static const String offersEndpoint =
      '$homeGoalUrl/therapists/therapistId/offers';
  static const String deleteOffer = '$homeGoalUrl/therapists/offers';

  // REVIEWS
  static const String reviewsEndpoint = '$homeGoalUrl/reviews';

  // SELF-HELP
  static const String selfHelpEndpoint = '$homeGoalUrl/blogs';

  //INSIGHTS
  static const String profileEndpoint = "$baseUrl/profile";
  static const String statsEndpoint = "$homeGoalUrl/stats";
  static const String matchStatsEndpoint = "$baseUrl/stats";

  // AGORA
  static const String agoraEndpoint = '$homeGoalUrl/token/generate';

  // AGORA
  static const String verificationEndpoint = '$homeGoalUrl/verification';

  // Goals Endpoint
  static const String goalsEndpoint = '$homeGoalUrl/goals';
  static const String goalsMembers = '$homeGoalUrl/goals/members';

  // Wallet Endpoint
  static const String getWallet = '$baseUrl/wallet';
  static const String stripeEndpoint = '$baseUrl/payment';
  static const String tiggerEndpoint =
      'https://api.stripe.com/v1/payment_intents';

  // Events Endpoint
  static const String eventsEndpoint = '$homeGoalUrl/events';
  static const String joinEvents = '$homeGoalUrl/events/join';
  static const String eventsMembers = '$homeGoalUrl/events/members';
  static const String eventsCalender = '$homeGoalUrl/events/calendar';

  // Matches Endpoint
  static const String likeEndpoint = '$homeGoalUrl/like';
  static const String matchesEndpoint = '$homeGoalUrl/matches';
  static const String reportUserEndpoint = '$homeGoalUrl/chat/report-user';
  static const String messageEndpoint = '$homeGoalUrl/message';
  static const String conversationEndpoint = '$homeGoalUrl/conversations';

  // Stories Endpoint
  static const String storiesEndpoint = '$homeGoalUrl/stories';

  // Plans Endpoint
  static const String plansEndpoint = '$baseUrl/plans';

  // Profile Endpoints
  static const String settingsEndpoint = '$baseUrl/settings';
  static const String profileEndpint = '$baseUrl/profile';
  static const String patchBio = '$baseUrl/profile/bio';
  static const String patchLocation = '$baseUrl/profile/location';
  static const String getSocialLinks = '$baseUrl/{id}';
  static const String updateSocialLinks = '$baseUrl/{id}';
  static const String preferencesEndpoint = '$baseUrl/preferences';
  static const String changePassword = '$baseUrl/profile/change-password';
  static const String deleteAccount = '$baseUrl/profile/delete-account';
}
