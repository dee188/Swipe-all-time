import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/model/profile/preference_model_res.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/account_main/data/get_requests/models/preferences_settings_model.dart';
import 'package:swipe/modules/profile/views/account_settings/account_settings_provider.dart';
import 'package:swipe/modules/profile/views/components/account_widgets_exporter.dart';
import 'package:swipe/modules/profile/views/widgets/notification_item_box.dart';

class PreferencesSettingsView extends StatefulHookConsumerWidget {
  const PreferencesSettingsView({super.key});

  @override
  ConsumerState<PreferencesSettingsView> createState() =>
      _PreferencesSettingsViewState();
}

class _PreferencesSettingsViewState
    extends ConsumerState<PreferencesSettingsView> {
  PreferenceSettingsInfo preferenceSettings = PreferenceSettingsInfo();

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileViewModelProvider);
    final notifier = ref.read(profileViewModelProvider.notifier);
    final preferenceModel = state.preferenceModel;
    final preferences = preferenceModel?.data?.isNotEmpty == true
        ? preferenceModel!.data!.first
        : null;

    final bool isPremiumUser =
        (HiveStorage.userPlan?.toLowerCase().contains('premium') ?? false);

    Future<void> refreshView() async {
      Future.microtask(() {
        notifier.fetchPreferences();
      });
    }

    useEffect(() {
      Future.microtask(() {
        ref.read(textControllersProvider.notifier).initializeTextController([
          TextControllerStrings.minAge,
          TextControllerStrings.maxAge,
          TextControllerStrings.minHeight,
          TextControllerStrings.maxHeight,
          TextControllerStrings.maxDistance,
        ]);
      });
      return null;
    }, []);

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: SizedBox(
            height: 24.h,
            width: 24.w,
            child: Center(
              child: SvgPicture.asset(
                AppImage.backIcon,
                colorFilter: ColorFilter.mode(
                  context.primaryColor,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
      ),
      // body: preferences == null
      //     ? const Center(child: LoadingWidget())
      body: RefreshIndicator(
        color: context.primaryColor,
        backgroundColor: context.whiteColor,
        onRefresh: refreshView,
        child: _buildPreferenceContent(
          context,
          isPremiumUser: isPremiumUser,
          preferences: preferences ?? PreferenceData(),
        ),
      ),
    );
  }

  Widget _buildPreferenceContent(
    BuildContext context, {
    required PreferenceData preferences,
    required bool isPremiumUser,
  }) {
    return SingleChildScrollView(
      padding:
          EdgeInsets.symmetric(horizontal: Constants.pageHorizontalPadding),
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          _buildSettingsSection(
            context,
            title: "General Preferences",
            items: [
              _buildPreferenceItem(
                label: "I'm interested in",
                description: preferences.genderPreference ?? "Not set",
              ),
              _buildDivider(context),
              _buildPreferenceItem(
                label: "Religion Preference",
                description: (preferences.religionPreference
                            ?.contains("Open to all") ??
                        false)
                    ? "Open to all"
                    : preferences.religionPreference?.join(", ") ?? "Not set",
              ),
              _buildDivider(context),
              _buildLockedPreferenceItem(
                label: "Preferred age",
                description: (preferences.ageRangePreference?.isNotEmpty ??
                        false)
                    ? "${preferences.ageRangePreference!.first} - ${preferences.ageRangePreference!.last}"
                    : "Not set",
                isLocked: false,
              ),
              _buildDivider(context),
              _buildLockedPreferenceItem(
                label: "Communication Style",
                description:
                    preferences.communicationStylePreference?.isNotEmpty == true
                        ? preferences.communicationStylePreference!.join(", ")
                        : "Not set",
                isLocked: false,
              ),
              _buildDivider(context),
              _buildLockedPreferenceItem(
                label: "Relationship Intentions",
                description:
                    preferences.relationshipIntentPreference?.isNotEmpty == true
                        ? preferences.relationshipIntentPreference!.join(", ")
                        : "Not set",
                isLocked: false,
              ),
            ],
          ),
          addVerticalSpacing(10),

          /// Lifestyle Preferences
          _buildSettingsSection(
            context,
            title: "Lifestyle Preferences",
            items: [
              _buildPreferenceItem(
                label: "Drinking",
                description: preferences.drinkingPreference ?? "No",
              ),
              _buildDivider(context),
              _buildPreferenceItem(
                label: "Smoking",
                description: preferences.smokingPreference ?? "No",
              ),
            ],
          ),

          /// Interests (chips)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: Wrap(
              spacing: 8,
              runSpacing: 10,
              children: (preferences.interestPreference ?? [])
                  .map(
                    (hobby) => Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: context.primaryColor.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: CustomText(
                        text: hobby.toString(),
                        size: 14.sp,
                        weight: FontWeight.w500,
                        color: context.primaryColor,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          addVerticalSpacing(20),

          _buildNotificationTypeRow(context),
          addVerticalSpacing(10),

          /// 🔓 Premium Section (auto unlock for Premium users)
          _buildSettingsSection(
            context,
            items: [
              _buildLockedPreferenceItem(
                label: "Ethnicity",
                description:
                    preferences.ethnicityPreference?.join(", ") ?? "All",
                isLocked: !isPremiumUser,
              ),
              _buildDivider(context),
              _buildLockedPreferenceItem(
                label: "Maximum Distance",
                description:
                    "${((preferences.maxDistancePreference ?? 200) / 10).toStringAsFixed(1)} km",
                isLocked: !isPremiumUser,
              ),
              _buildDivider(context),
              _buildLockedPreferenceItem(
                label: "Fitness or activity level",
                description:
                    preferences.fitnessLevelPreference?.join(", ") ?? "Active",
                isLocked: !isPremiumUser,
              ),
              _buildDivider(context),
              _buildLockedPreferenceItem(
                label: "Preferred height",
                description: (preferences.heightRangePreference?.isNotEmpty ??
                        false)
                    ? "${HelperFunctions.convertCmToHeight(preferences.heightRangePreference!.first.toInt())} - ${HelperFunctions.convertCmToHeight(preferences.heightRangePreference!.last.toInt())}"
                    : "All",
                isLocked: !isPremiumUser,
              ),
              _buildDivider(context),
              _buildLockedPreferenceItem(
                label: "Political/Ideological Views",
                description: (preferences.politicalViewsPreference == null ||
                        preferences.politicalViewsPreference!.isEmpty)
                    ? "Conservative"
                    : preferences.politicalViewsPreference.toString(),
                isLocked: !isPremiumUser,
              ),
            ],
          ),
          addVerticalSpacing(20),

          /// Values and Dealbreakers
          _buildSettingsSection(
            context,
            title: "Values and Dealbreakers",
            items: [
              _buildLockedPreferenceItem(
                label: "Important values",
                description:
                    (preferences.importantValuesPreference?.isNotEmpty ?? false)
                        ? preferences.importantValuesPreference!.join(", ")
                        : "Family-oriented",
                isLocked: !isPremiumUser,
              ),
              _buildDivider(context),
              _buildLockedPreferenceItem(
                label: "Dealbreakers",
                description:
                    (preferences.dealBreakersPreference?.isNotEmpty ?? false)
                        ? preferences.dealBreakersPreference!.join(", ")
                        : "Doesn't want kids",
                isLocked: !isPremiumUser,
              ),
            ],
          ),
          addVerticalSpacing(20),
        ],
      ),
    );
  }

  /// Header
  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        addVerticalSpacing(10),
        CustomText(
          text: "Preference",
          size: 38.sp,
          weight: FontWeight.w700,
          color: context.blackColor,
        ),
        addVerticalSpacing(30),
      ],
    );
  }

  /// Section wrappers and preference item builders (same as before)
  Widget _buildSettingsSection(
    BuildContext context, {
    String? title,
    required List<Widget> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          CustomText(
            text: title,
            size: 16.sp,
            weight: FontWeight.w500,
            color: context.blackColor,
          ),
          addVerticalSpacing(10),
        ],
        AccountItemSessionBox(
          backgroundColor: context.isDarkMode ? context.buttonTextColor : null,
          boxPadding: const EdgeInsets.symmetric(horizontal: 5, vertical: 20),
          children: items,
        ),
        addVerticalSpacing(20),
      ],
    );
  }

  Widget _buildPreferenceItem({
    required String label,
    required String description,
    Function(String savedValue)? onChange,
  }) {
    final settingsNotifier = ref.read(accountSettingsProvider.notifier);
    return NotificationItemBox(
      label: label,
      description: description,
      isArrow: true,
      onTapped: () {
        settingsNotifier.openPreferenceSheet(
          label,
          isProfile: false,
          onChange: onChange,
        );
      },
    ).paddingSymmetric(horizontal: 10);
  }

  Widget _buildLockedPreferenceItem({
    required String label,
    String description = "",
    bool isLocked = false,
    bool? isArrow,
  }) {
    return NotificationItemBox(
      label: label,
      description: description,
      isLocked: isLocked,
      isArrow: isArrow ?? true,
      onTapped: () {
        if (isLocked) {
          Get.toNamed(Routes.subscriptionMainScreen);
        } else {
          ref.read(accountSettingsProvider.notifier).openPreferenceSheet(
                label,
                isProfile: false,
              );
        }
      },
    ).paddingSymmetric(horizontal: 10);
  }

  Widget _buildDivider(BuildContext context) {
    return Column(
      children: [
        addVerticalSpacing(15),
        Divider(
          height: 0,
          thickness: 1,
          color: context.isDarkMode ? HexColor("#252424") : HexColor("#E8E7E7"),
        ),
        addVerticalSpacing(25),
      ],
    );
  }

  Widget _buildNotificationTypeRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomText(
          text: "Premium Preferences",
          size: 16,
          weight: FontWeight.w500,
          color: context.blackColor,
        ),
        CustomTextButton(
          text: "",
          onClick: _navigateToSubscriptionScreen,
          child: Row(
            children: [
              SvgPicture.asset(
                AppImage.crownIcon,
                height: 24,
                colorFilter: ColorFilter.mode(
                  context.purpleColor,
                  BlendMode.srcIn,
                ),
              ),
              addHorizontalSpacing(5),
              CustomText(
                text: "Go Premium",
                size: 16,
                color: context.purpleColor,
                weight: FontWeight.w500,
                fontFamily: "Lato",
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _navigateToSubscriptionScreen() {
    Get.toNamed(Routes.subscriptionMainScreen);
  }
}
