import '../utils/config_reader.dart';

class LocalDataString {
  static const String appUserToken = "app_user_token";
  static const String isFirstTime = "is_first_time";
  static const String appUserMobile = "app_user_mobile";
  static const String appUserEmail = "app_user_email";
  static const String appUserStatus = "app_user_status";
  static const String appUserPermissions = "app_user_permissions";
  static const String stillOnboarding = "still_onboarding";
  static String? apiToken = ConfigReader.get<String>("api_token");
  static const String savedKeys = "saved_keys";
  static const String appThemeName = "app_theme_name";
  static const String lastOnboardingPath = "last_onboarding_path";
}
