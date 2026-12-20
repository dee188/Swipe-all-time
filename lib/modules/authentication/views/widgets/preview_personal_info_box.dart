import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/models/profile_details_model.dart';
import 'package:swipe/modules/authentication/views/widgets/profile_preview_header.dart';
import 'package:swipe/modules/profile/model/basic_info_model.dart';
import 'package:swipe/modules/profile/view_model/insight_view_model.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/account_main/data/get_requests/providers/settings_get_preference_provider.dart';
import 'package:swipe/modules/profile/views/account_settings/account_settings_provider.dart';
import 'package:swipe/modules/profile/views/components/account_widgets_exporter.dart';
import 'package:swipe/modules/profile/views/widgets/account_settings_widget_exporter.dart';
import 'package:swipe/res/string_extension.dart';

class PreviewPersonalInfoSection extends HookConsumerWidget {
  const PreviewPersonalInfoSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountInfo = ref.watch(insightViewModelProvider);
    final profileState = ref.watch(profileViewModelProvider);
    final profileInfo = profileState.profileDetails ?? ProfileDetailsInfo();
    final basicInfo = accountInfo.profileStats?.data;
    final preferenceInfo = ref.watch(settingsPreferenceProvider);

    final state = ref.watch(profileViewModelProvider);
    final notifier = ref.read(accountSettingsProvider.notifier);
    final profileData = state.userProfileModel;
    final userProfile = (profileData?.data?.isNotEmpty ?? false)
        ? profileData!.data!.first
        : null;

    // Initialize preferences into text controllers etc.
    useEffect(() {
      Future.microtask(() {
        ref.read(accountSettingsProvider.notifier).fillPreferences(
              preferenceInfo,
              profileInfo,
            );
      });
      return null;
    }, []);

    // Prefer staged value; fallback to profile model; finally "Not set"
    // final interestedInDisplay =
    //     (preferenceInfo.genderPreference?.isNotEmpty ?? false)
    //         ? preferenceInfo.genderPreference!.join(", ")
    //         : "Not set";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ProfilePreviewSubHeader(label: "Personal Information"),
        addVerticalSpacing(AppSpacing.medium),
        AccountItemSessionBox(
          backgroundColor: context.isDarkMode ? context.buttonTextColor : null,
          boxPadding: const EdgeInsets.symmetric(horizontal: 5, vertical: 20),
          children: [
            _buildBasicInfoItem(
              notifier,
              label: "Basic information",
              description: _getBasicInfo(basicInfo),
            ),
            // _buildDivider(context),
            // _buildInfoItem(
            //   notifier,
            //   label: "I’m interested in",
            //   description: interestedInDisplay,
            // ),
            // _buildDivider(context),
            // _buildInfoItem(
            //   notifier,
            //   label: "Religion",
            //   description: userProfile?.religion ?? "Not set",
            // ),
            _buildDivider(context),
            _buildInfoItem(
              notifier,
              label: "Drinking",
              description: userProfile?.drinking ?? "Not set",
            ),
            _buildDivider(context),
            _buildInfoItem(
              notifier,
              label: "Smoking",
              description: userProfile?.smoking ?? "Not set",
            ),
            _buildDivider(context),
            _buildInfoItem(
              notifier,
              label: "Communication Style",
              description:
                  userProfile?.communicationStyle?.join(", ") ?? "Not set",
            ),
            _buildDivider(context),
            _buildInfoItem(
              notifier,
              label: "Location",
              description: profileInfo.location?.address ??
                  "Your address will show here",
              onTap: () {
                _navigateToLocationScreen(ref);
              },
            ),
            _buildDivider(context),
            _buildInfoItem(
              notifier,
              label: "Important values",
              description:
                  userProfile?.importantValues?.join(", ") ?? "Not set",
            ),
            _buildDivider(context),
            _buildInfoItem(
              notifier,
              label: "Dealbreakers",
              description: userProfile?.dealBreakers?.join(", ") ?? "Not set",
            ),
            // _buildDivider(context),
            // _buildInfoItem(
            //   notifier,
            //   label: "Ethnicity",
            //   description: accountInfo.ethnicity ?? "Not set",
            // ),
            _buildDivider(context),
            _buildInfoItem(
              notifier,
              label: "Relationship Intentions",
              description: userProfile?.relationshipIntention ??
                  preferenceInfo.relationshipType?.toUpperCase() ??
                  "Not set",
            ),
            _buildDivider(context),
            _buildInfoItem(
              notifier,
              label: "Fitness or activity level",
              description: userProfile?.fitnessLevel ?? "Not set",
            ),
            _buildDivider(context),
            _buildInfoItem(
              notifier,
              label: "Political/Ideological Views",
              description: userProfile?.politicalViews ?? "Not set",
            ),
          ],
        ),
      ],
    );
  }

  String _getBasicInfo(BasicInfoData? basicInfo) {
    if (basicInfo?.name == null || basicInfo?.dateOfBirth == null) {
      return "Update your name and date of birth";
    }

    final now = DateTime.now();
    final dob = basicInfo!.dateOfBirth!;
    final age = now.year -
        dob.year -
        ((now.month < dob.month ||
                (now.month == dob.month && now.day < dob.day))
            ? 1
            : 0);

    final gender = (basicInfo.gender ?? '').isNotEmpty
        ? basicInfo.gender!.toLowerCase()
        : 'unspecified';

    return "${basicInfo.name?.toTitleCase}, $age years old ${gender.toTitleCase}"
        .trim();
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

  Widget _buildInfoItem(
    AccountSettingsNotifier notifier, {
    required String label,
    required String description,
    bool hideArrow = false,
    VoidCallback? onTap,
  }) {
    return NotificationItemBox(
      label: label,
      description: description,
      isArrow: !hideArrow,
      isLoading: false,
      onTapped: hideArrow
          ? null
          : onTap ??
              () {
                notifier.openPreferenceSheet(
                  label,
                  isProfile: true,
                  onChange: (String savedValue) {
                    log.d(":::: Updated $label => $savedValue");
                    notifier.updateAccountInfo({label: savedValue});
                  },
                );
              },
    ).paddingSymmetric(horizontal: 10.w);
  }

  Widget _buildBasicInfoItem(
    AccountSettingsNotifier notifier, {
    required String label,
    required String description,
  }) {
    return NotificationItemBox(
      label: label,
      description: description,
      isArrow: false,
      isLoading: false,
      onTapped: () {},
    ).paddingSymmetric(horizontal: 10.w);
  }

  void _navigateToLocationScreen(WidgetRef ref) {
    ref.read(buttonEventsHelperProvider.notifier).updateState({
      "locationUpdate": "fromPreview",
    });
    Get.toNamed(Routes.createLocationScreen);
  }
}
