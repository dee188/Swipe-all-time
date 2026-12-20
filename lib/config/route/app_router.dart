import 'package:get/get.dart';
import 'package:swipe/core/image_handler/full_screen_render.dart';
import 'package:swipe/core/liveliness/view/face_detection.dart'
    show FaceDetector;
import 'package:swipe/core/liveliness/view/face_verification_preview_view.dart'
    show FaceVerificationPreviewView;
import 'package:swipe/core/video_handler/simple_video_view.dart';
import 'package:swipe/modules/authentication/views/components/age_distance_pref.dart';
import 'package:swipe/modules/authentication/views/components/entinicity_selection_view.dart'
    show EthnicitySelectionView;
import 'package:swipe/modules/authentication/views/components/onboarding_view_exporter.dart';
import 'package:swipe/modules/authentication/views/components/profile_view_exporter.dart';
import 'package:swipe/modules/authentication/views/forgot_password_view.dart';
import 'package:swipe/modules/authentication/views/login_screen.dart';
import 'package:swipe/modules/authentication/views/reset_password_view.dart'
    show ResetPasswordView;
import 'package:swipe/modules/chat/domain/states/agora_state.dart';
import 'package:swipe/modules/chat/presentation/audio_call/view/audio_call_views_exporter.dart';
import 'package:swipe/modules/chat/presentation/chat_main/view/chat_views_exporter.dart';
import 'package:swipe/modules/dashboard_box/dashboard_nav_handler.dart';
import 'package:swipe/modules/events/data/model/event_model_res.dart';
import 'package:swipe/modules/events/data/model/event_req_model.dart';
import 'package:swipe/modules/events/presentation/event_main/view/events_view_exporter.dart';
import 'package:swipe/modules/home/views/notification/presentation/view/notification_view.dart';
import 'package:swipe/modules/home/views/status_and_likes/view/create_text_status_view.dart';
import 'package:swipe/modules/home/views/status_and_likes/view/my_story_details_view.dart';
import 'package:swipe/modules/home/views/status_and_likes/view/my_story_view.dart';
import 'package:swipe/modules/home/views/status_and_likes/view/other_story_details_view.dart';
import 'package:swipe/modules/home/views/status_and_likes/view/status_main_view.dart';
import 'package:swipe/modules/home/views/status_and_likes/view/status_preview_view.dart';
import 'package:swipe/modules/matches/presentation/components/match_views_exporter.dart';
import 'package:swipe/modules/profile/views/components/account_settings_view_exporter.dart';
import 'package:swipe/modules/profile/views/components/account_view_exporter.dart';
import 'package:swipe/modules/profile/views/components/goal_view_exporter.dart';
import 'package:swipe/modules/profile/views/components/help_views_exporter.dart';
import 'package:swipe/modules/profile/views/components/match_insight.dart';
import 'package:swipe/modules/profile/views/components/reach_insights.dart';
import 'package:swipe/modules/profile/views/components/settings_main_view.dart'
    show SettingsMainView;
import 'package:swipe/modules/profile/views/components/subscription_view_exporter.dart';
import 'package:swipe/modules/profile/views/components/verification_views_exporter.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/discover_therapist_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/components/all_reviews.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/components/booking_session_sheet.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/components/consultation_history.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/components/therapist_advert_view.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/components/therapist_credentials.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/components/therapist_dashboard.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/components/therapist_personal_info.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/components/therapist_practice_approach.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/components/therapist_profession_info.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/components/therapist_profile_view.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/components/wellbeing_main_view.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/others/self_help_library.dart';

class Routes {
  // static const String initial = "/";
  static const String onboardingMain = "/onboarding_main";
  static const String onboardingAuthMethodScreen =
      "/onboarding_auth_methods_screen";
  static const String onboardingPhoneRegScreen = "/onboarding_phone_reg_screen";
  static const String onboardingOTPScreen = "/onboarding_otp_screen";
  static const String createPasswordScreen = "/create_password_screen";
  static const String confirmPasswordScreen = "/confirm_password_screen";
  static const String createEmailScreen = "/create_email_screen";
  static const String notificationPermissionScreen =
      "/notification_permission_screen";
  static const String createLocationScreen = "/create_location_screen";
  static const String loginMainScreen = "/login_main_screen";
  static const String forgetPasswordScreen = "/forget_password_screen";
  static const String getStartedScreen = "/get_started_screen";
  static const String fullNameScreen = "/full_name_screen";
  static const String dobSelectionScreen = "/dob_selection_screen";
  static const String essentialSelectionScreen = "/essentials_selection_screen";
  static const String genderSelectionScreen = "/gender_selection_screen";
  static const String expectationSelectionScreen =
      "/expectation_selection_screen";
  static const String uploadPictureScreen = "/upload_picture_screen";
  static const String continueGetStartedScreen = "/continue_get_started_screen";
  static const String likeMeetSelectionScreen = "/like_meet_selection_screen";
  static const String religionSelectionScreen = "/religion_selection_screen";
  static const String ethnicitySelectionScreen = "/ethnicity_selection_screen";
  static const String alcoholSelectionScreen = "/alcohol_selection_screen";
  static const String relationshipSelectionScreen =
      "/relationship_selection_screen";
  static const String smokeSelectionScreen = "/smoke_selection_screen";
  static const String languageSelectionScreen = "/language_selection_screen";
  static const String communicationSelectionScreen =
      "/communication_selection_screen";
  static const String ageDistancePrefScreen = "/age_distance_pref_screen";
  static const String interestSelectionScreen = "/interest_selection_screen";
  static const String profileKnowMoreScreen = "/profile_know_more_screen";
  static const String dashboardScreen = "/dashboard_screen";
  static const String helpMainScreen = "/help_main_screen";
  static const String appHelpScreen = "/app_help_screen";
  static const String communityGuidelinesScreen =
      "/community_guidelines_screen";
  static const String safetyGuidelinesScreen = "/safety_guidelines_screen";
  static const String privacyPolicyScreen = "/privacy_policy_screen";
  static const String supportScreen = "/support_screen";
  static const String crisisSupportScreen = "/crisis_support_screen";
  static const String supportFaqScreen = "/support_faq_screen";
  static const String helpSupportFaqScreen = "/help_support_faq_screen";
  static const String helpSupportScreen = "/help_support_screen";
  static const String accountSettingsScreen = "/account_settings_screen";
  static const String notificationSettingsScreen =
      "/notification_settings_screen";
  static const String preferencesSettingsScreen =
      "/preferences_settings_screen";
  static const String deleteAccountScreen = "/delete_account_screen";
  static const String subscriptionMainScreen = "/subscription_main_screen";
  static const String premiumPlanScreen = "/premium_plan_screen";
  static const String boostProfileMainScreen = "/boost_profile_main_screen";
  static const String manageSubscriptionScreen = "/manage_subscription_screen";
  static const String profilePreviewScreen = "/profile_preview_screen";
  static const String wellBeingMainScreen = "/well_being_main_screen";
  static const String reachInsight = '/reach_insight_screen';
  static const String matchedInsight = '/matched_insight_screen';
  static const String statusMainScreen = "/status_main_screen";
  static const String emailNotificationSettingScreen =
      "/email_notification_settings_screen";
  static const String userDetailsScreen = "/user_details_screen";
  static const String createTextStatusScreen = "/create_text_status_screen";
  static const String upcomingEventScreen = "/upcoming_event_screen";
  static const String pastEventsScreen = "/past_event_screen";
  static const String eventDetailsScreen = "/event_details_screen";
  static const String eventDeepDetailsScreen = "/event_deep_details_screen";
  static const String eventPassScreen = "/event_pass_screen";
  static const String eventPassDownloadScreen = "/event_pass_download_screen";
  static const String eventSearchScreen = "/event_event_search_screen";
  static const String createEventScreen = "/create_event_screen";
  static const String manageEventScreen = "/manage_event_screen";
  static const String attendeeEventScreen = "/attendee_event_screen";
  static const String schedulingEventScreen = "/scheduling_event_screen";
  static const String chatRoomScreen = "/chat_room_screen";
  static const String outgoingAudioCallScreen = "/outgoing_audio_call_screen";
  static const String incomingAudioCallScreen = "/incoming_audio_call_screen";
  static const String notificationScreen = "/notification_screen";
  static const String myStoryScreen = "/my_story_screen";
  static const String statusPreviewScreen = "/status_preview_screen";
  static const String myStoryDetailsScreen = "/my_story_details_screen";
  static const String otherStoryDetailsScreen = "/other_story_details_screen";
  static const String verificationMainScreen = "/verification_main_screen";
  static const String takeSelfieScreen = "/take_selfie_screen";
  static const String idVerificationIntroScreen =
      "/id_verification_intro_screen";
  static const String selectIdentityScreen = "/select_identity_screen";
  static const String identityVerificationScreen =
      "/identity_verification_screen";
  static const String verificationSnapScreen = "/verification_snap_screen";
  static const String imageFullScreen = "/image_full_screen";
  static const String goalMainScreen = "/goal_main_screen";
  static const String goalDetailsScreen = '/goal/details';
  static const String createGoalScreen = "/create_goal_screen";
  static const String selfHelpLibraryPage = "/self_help_library";
  static const String introScreen = "/intro_screen";
  static const String splashScreen = "/";
  static const String resetPasswordScreen = "/reset_password_screen";
  static const String editGoalScreen = "/edit_goal_screen";
  static const String settingsScreen = "/settings_screen";
  static const String relationshipTypeScreen = "/relationship_type_screen";
  static const String editEventScreen = "/edit_event_screen";
  static const String faceVerificationScreen = "/face_verification_screen";
  static const String faceVerificationPreviewScreen =
      "/face_verification_preview_screen";

  static const String therapistDashboard = "/therapist_dashboard";
  static const String therapistProfileView = "/therapist_profile_view";
  static const String therapistAdvertView = "/therapist_adevert_view";
  static const String therapistProfileSetup = "/therapist_personal_info";
  static const String therapistProfessionSetup = "/therapy_profession_setup";
  static const String therapistCredentials = "/therapist_credentials";
  static const String therapistApproach = "/therapist_approach";
  static const String bookSessionPage = "/bookSessionPage";
  static const String allReviewsPage = '/allReviewsPage';
  static const String consultationHistoryView = "/consultationHistoryView";
}

List<GetPage> appRouters() {
  return [
    GetPage(
      name: Routes.onboardingMain,
      page: () => OnboardingMain(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.onboardingAuthMethodScreen,
      page: () => OnboardingAuthMethodsScreen(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.onboardingPhoneRegScreen,
      page: () => OnboardingPhoneNumberInputView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.onboardingOTPScreen,
      page: () => OnboardingOTPInputView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.createPasswordScreen,
      page: () => CreatePasswordScreen(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.confirmPasswordScreen,
      page: () => ConfirmPasswordScreen(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.createEmailScreen,
      page: () => EmailCreationScreen(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.notificationPermissionScreen,
      page: () {
        final args = Get.arguments;
        final bool isFromSocialAuth = args is bool ? args : false;
        return NotificationPermissionScreen(isFromSocialAuth: isFromSocialAuth);
      },
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.createLocationScreen,
      page: () {
        final args = Get.arguments;
        final bool isFromSocialAuth = args is bool ? args : false;
        return LocationCreationScreen(isFromSocialAuth: isFromSocialAuth);
      },
      transition: Transition.fade,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),

    ///
    /// LOGIN
    ///
    GetPage(
      name: Routes.loginMainScreen,
      page: () => LoginMainView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),

    ///
    /// FORGET PASSWORD
    ///
    GetPage(
      name: Routes.forgetPasswordScreen,
      page: () => ForgetPasswordView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),

    ///
    /// PROFILE
    ///
    GetPage(
      name: Routes.getStartedScreen,
      page: () {
        final args = Get.arguments;
        final bool isFromSocialAuth = args is bool ? args : false;
        return GetStartedView(isFromSocialAuth: isFromSocialAuth);
      },
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.fullNameScreen,
      page: () => FullNameInputView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.dobSelectionScreen,
      page: () => DOBSelectionView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.essentialSelectionScreen,
      page: () => EssentialSelectionView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.genderSelectionScreen,
      page: () => GenderSelectionView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.expectationSelectionScreen,
      page: () => ExpectationSelectionView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.uploadPictureScreen,
      page: () => UploadPictureView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.continueGetStartedScreen,
      page: () => ContinueGetStartedView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.likeMeetSelectionScreen,
      page: () => LikeMeetSelectionView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.religionSelectionScreen,
      page: () => ReligionSelectionView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.alcoholSelectionScreen,
      page: () => AlcoholSelectionView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.relationshipSelectionScreen,
      page: () => RelationshipSelectionView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.smokeSelectionScreen,
      page: () => SmokeSelectionView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.languageSelectionScreen,
      page: () => LanguageSelectionView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.communicationSelectionScreen,
      page: () => CommunicationSelectionView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.interestSelectionScreen,
      page: () => InterestsSelectionView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.ageDistancePrefScreen,
      page: () => AgeDistancePreferenceView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.profileKnowMoreScreen,
      page: () => ProfileKnowMoreView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),

    ///
    /// DASHBOARD
    ///
    GetPage(
      name: Routes.dashboardScreen,
      page: () => DashboardNavHandler(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),

    ///
    /// ACCOUNT
    ///
    GetPage(
      name: Routes.helpMainScreen,
      page: () => HelpMainView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.communityGuidelinesScreen,
      page: () => CommunityGuideView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.safetyGuidelinesScreen,
      page: () => SafetyGuideView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.appHelpScreen,
      page: () => AppHelpView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.privacyPolicyScreen,
      page: () => PrivacyPolicyView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.supportScreen,
      page: () => SupportView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.crisisSupportScreen,
      page: () => CrisisSupportView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.supportFaqScreen,
      page: () => SupportFAQView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.helpSupportFaqScreen,
      page: () => HelpSupportFAQView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.ethnicitySelectionScreen,
      page: () => EthnicitySelectionView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.helpSupportScreen,
      page: () => HelpSupportView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.accountSettingsScreen,
      page: () => AccountSettingsView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.notificationSettingsScreen,
      page: () => NotificationSettingsView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.emailNotificationSettingScreen,
      page: () => EmailNotificationSettingsView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.preferencesSettingsScreen,
      page: () => PreferencesSettingsView(),
      transition: Transition.fade,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.deleteAccountScreen,
      page: () => DeleteAccountView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.subscriptionMainScreen,
      page: () => SubscriptionMainView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),

    GetPage(
      name: Routes.premiumPlanScreen,
      page: () => PremiumPlanView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.boostProfileMainScreen,
      page: () => BoostProfileMainView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.manageSubscriptionScreen,
      page: () => ManageSubscriptionView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.profilePreviewScreen,
      page: () => ProfilePreviewView(),
      transition: Transition.native,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.wellBeingMainScreen,
      page: () {
        final args = Get.arguments;
        final bool isTherapist = args is bool ? args : false;
        return WellBeingScreen(isTherapist: isTherapist);
      },
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),

    GetPage(
      name: Routes.statusMainScreen,
      page: () => StatusMainView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.userDetailsScreen,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        final userId = args?["userId"]?.toString();
        final imageUrl = args?["imageUrl"]?.toString();
        return UserDetailsView(
          userId: userId,
          imageUrl: imageUrl,
        );
      },
      transition: Transition.native,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: Routes.reachInsight,
      page: () => ReachInsight(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.matchedInsight,
      page: () => MatchedInsight(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),

    GetPage(
      name: Routes.editGoalScreen,
      page: () => EditGoalView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.resetPasswordScreen,
      page: () => ResetPasswordView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.createTextStatusScreen,
      page: () => CreateTextStatusView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.upcomingEventScreen,
      page: () {
        final upcomingEvents = Get.arguments as List<EventInfo>;
        return UpcomingEventsView(upcomingEvents: upcomingEvents);
      },
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.pastEventsScreen,
      page: () {
        final pastEvents = Get.arguments as List<EventInfo>;
        return PastEventsView(pastEvents: pastEvents);
      },
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.eventDetailsScreen,
      page: () {
        final eventInfo = Get.arguments as EventInfo; // 👈 grab argument
        return EventDetailsScreen(eventInfo: eventInfo);
      },
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: Routes.eventPassScreen,
      page: () => EventPassView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.eventPassDownloadScreen,
      page: () => EventPassDownloadView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.eventSearchScreen,
      page: () => EventSearchScreen(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.createEventScreen,
      page: () => CreateEventView(),
      transition: Transition.fade,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.manageEventScreen,
      page: () => ManageEventsView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.attendeeEventScreen,
      page: () => EventAttendeesView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.schedulingEventScreen,
      page: () => SchedulingEventView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.chatRoomScreen,
      page: () => ChatRoomView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.outgoingAudioCallScreen,
      page: () {
        final recieverInfo = Get.arguments as RecieverlUserInfo;
        return OutgoingCallView(receiverInfo: recieverInfo);
      },
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.incomingAudioCallScreen,
      page: () => IncomingCallView(),
      transition: Transition.fade,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.notificationScreen,
      page: () => NotificationView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.myStoryScreen,
      page: () => MyStoryView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.myStoryDetailsScreen,
      page: () => MyStoryDetailsView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),

    GetPage(
      name: Routes.otherStoryDetailsScreen,
      page: () => OtherStoryDetailsView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.statusPreviewScreen,
      page: () => StatusPreviewScreen(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.verificationMainScreen,
      page: () => VerificationMainView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.takeSelfieScreen,
      page: () => TakeSelfieView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.idVerificationIntroScreen,
      page: () => IdVerificationIntroView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.selectIdentityScreen,
      page: () => SelectIdentityView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.identityVerificationScreen,
      page: () => IdentityVerificationView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.verificationSnapScreen,
      page: () => VerificationSnapView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.imageFullScreen,
      page: () => ImageFullScreenView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.goalMainScreen,
      page: () => GoalMainView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.createGoalScreen,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        final mode = args?["mode"] ?? "create";
        final goal = args?["goal"];

        return CreateGoalView(
          mode: mode,
          goal: goal,
        );
      },
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: Routes.selfHelpLibraryPage,
      page: () {
        return SelfHelpLibraryPage();
      },
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: Routes.therapistProfileSetup,
      page: () => TherapistPersonalProfileStep(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.therapistProfessionSetup,
      page: () => TherapistProfessionSetup(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.therapistCredentials,
      page: () => TherapistCredentialSetup(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.therapistApproach,
      page: () => TherapyApproachStep(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.therapistDashboard,
      page: () => TherapyDashboardView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.therapistProfileView,
      page: () {
        final therapist = Get.arguments as DiscoverTherapistList;
        return TherapistProfileView(therapist: therapist);
      },
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.therapistAdvertView,
      page: () => TherapistAdvertView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.bookSessionPage,
      page: () {
        final therapist = Get.arguments as DiscoverTherapistList;
        return BookSessionPage(therapist: therapist);
      },
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: Routes.consultationHistoryView,
      page: () {
        return ConsultationHistoryView();
      },
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: Routes.allReviewsPage,
      page: () {
        return ReviewsPage();
      },
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: Routes.introScreen,
      page: () => VideoPlayerScreen(
          // frames: HelperFunctions.frames,
          ),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.splashScreen,
      page: () => SplashScreen(),
      // page: () => FaceScanTest(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.editEventScreen,
      page: () {
        final event = Get.arguments as EventRequestModel;
        return EditEventView(event: event);
      },
      transition: Transition.fadeIn,
      transitionDuration: Duration(milliseconds: 300),
    ),

    GetPage(
      name: Routes.faceVerificationScreen,
      page: () => FaceDetector(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.faceVerificationPreviewScreen,
      page: () => FaceVerificationPreviewView(),
      transition: Transition.fade,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.settingsScreen,
      page: () => SettingsMainView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
    GetPage(
      name: Routes.relationshipTypeScreen,
      page: () => RelationshipTypeSelectionView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),

    ///
    ///DEEPLINK ROUTES
    ///
    GetPage(
      name: Routes.goalDetailsScreen,
      page: () => GoalDetailsView(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),

    GetPage(
      name: Routes.eventDeepDetailsScreen,
      page: () => EventDeepDetailsScreen(),
      transition: Transition.fadeIn,
      transitionDuration: Duration(
        milliseconds: 300,
      ),
    ),
  ];
}
