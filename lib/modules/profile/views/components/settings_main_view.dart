import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/custom_web_viewer.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/model/profile/settings_model_res.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/account_settings/account_settings_provider.dart';
import 'package:swipe/modules/profile/views/components/account_widgets_exporter.dart';
import 'package:swipe/modules/profile/views/widgets/settings_item_box.dart';

class SettingsMainView extends ConsumerWidget {
  const SettingsMainView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileViewModelProvider);
    final notifier = ref.read(profileViewModelProvider.notifier);
    final settingsModel = state.settingsModel;
    final userSettings = settingsModel?.data?.isNotEmpty == true
        ? settingsModel!.data!.first
        : null;

    Future<void> refreshView() async {
      Future.microtask(() {
        notifier.fetchSettings();
      });
    }

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: context.backgroundColor,
      ),
      body: RefreshIndicator(
        color: context.primaryColor,
        backgroundColor: context.whiteColor,
        onRefresh: refreshView,
        child: SafeArea(
          bottom: false,
          child: userSettings == null
              ? const Center(child: CircularProgressIndicator.adaptive())
              : _buildSettingsContent(context, ref, userSettings),
        ),
      ),
    );
  }

  Widget _buildSettingsContent(
    BuildContext context,
    WidgetRef ref,
    SettingsData userSettings,
  ) {
    return SingleChildScrollView(
      padding:
          EdgeInsets.symmetric(horizontal: Constants.pageHorizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          addVerticalSpacing(AppSpacing.small),
          PageHeaderText(label: "Settings"),
          addVerticalSpacing(AppSpacing.medium),

          /// Profile
          _sectionBox(
            context,
            title: "Profile",
            children: [
              SettingsItemBox(
                label: "Pause profile",
                switchInitialState: userSettings.pauseProfile ?? false,
                description:
                    "Pausing prevents your profile from being shown to new people.",
                onChange: (isEnable) {
                  ref.read(accountSettingsProvider.notifier).updateAccountInfo({
                    "pause_profile": isEnable,
                  });
                },
              ),
              addVerticalSpacing(AppSpacing.xLarge),
              SettingsItemBox(
                label: "Allow only verified match",
                switchInitialState: userSettings.onlyVerifiedMatch ?? false,
                description: "Only verified people can like your profile.",
                onChange: (isEnable) {
                  ref.read(accountSettingsProvider.notifier).updateAccountInfo({
                    "only_verified_match": isEnable,
                  });
                },
              ),
              addVerticalSpacing(AppSpacing.xLarge),
              SettingsItemBox(
                label: "Hide goals",
                switchInitialState: userSettings.hideGoals ?? false,
                description: "Do not display your goals.",
                onChange: (isEnable) {
                  ref.read(accountSettingsProvider.notifier).updateAccountInfo({
                    "hide_goals": isEnable,
                  });
                },
              ),
            ],
          ),

          /// Safety
          _sectionBox(
            context,
            title: "Safety",
            children: [
              SettingsItemBox(
                label: "Verification",
                description: userSettings.isUserVerified == true
                    ? "You are verified."
                    : "You are not verified yet.",
                customTail: VerificationStatusBox(
                  status: userSettings.isUserVerified == true
                      ? "Verified"
                      : "Unverified",
                ),
              ),
            ],
          ),

          /// Phone & Email
          _sectionBox(
            context,
            title: "Phone & Email",
            children: [
              SettingsItemBox(
                label: userSettings.phoneStatus?.phone ?? "NIL",
                customTail: VerificationStatusBox(
                  status: userSettings.phoneStatus?.status == true
                      ? "Verified"
                      : "Unverified",
                ),
              ),
              addVerticalSpacing(AppSpacing.medium),
              SettingsItemBox(
                label: "Email", // Static as not provided in model
                customTail: VerificationStatusBox(status: "Verified"),
              ),
            ],
          ),

          /// Notifications
          _sectionBox(
            context,
            title: "Notifications",
            children: [
              SettingsItemBox(
                label: "Push Notifications",
                isArrow: true,
                onTapped: () => Get.toNamed(Routes.notificationSettingsScreen),
              ),
            ],
          ),

          /// Legal
          _sectionBox(
            context,
            title: "Legal",
            children: [
              SettingsItemBox(
                label: "Privacy Policy",
                isArrow: true,
                onTapped: () => Get.to(
                  () => WebViewScreen(
                    url: "https://www.soulswipe.co.uk/privacy.html",
                    title: "Privacy Policy",
                  ),
                ),
              ),
              addVerticalSpacing(AppSpacing.medium),
              SettingsItemBox(
                label: "Terms of Service",
                isArrow: true,
                onTapped: () => Get.to(
                  () => WebViewScreen(
                    url: "https://www.soulswipe.co.uk/terms.html",
                    title: "Terms of Service",
                  ),
                ),
              ),
            ],
          ),

          // /// Community
          // _sectionBox(
          //   context,
          //   title: "Community",
          //   children: [
          //     SettingsItemBox(
          //       label: "Community Guidelines",
          //       isArrow: true,
          //       onTapped: () => Get.to(
          //         () => WebViewScreen(
          //           url: "https://soulswipe.co.uk/info-sharing",
          //           title: "Community Guidelines",
          //         ),
          //       ),
          //     ),
          //     addVerticalSpacing(AppSpacing.medium),
          //     SettingsItemBox(
          //       label: "Safety Guidelines",
          //       isArrow: true,
          //       onTapped: () => Get.to(
          //         () => WebViewScreen(
          //           url: "https://soulswipe.co.uk/safety",
          //           title: "Safety Guidelines",
          //         ),
          //       ),
          //     ),
          //     addVerticalSpacing(AppSpacing.medium),
          //     SettingsItemBox(
          //       label: "Privacy preferences",
          //       isArrow: true,
          //       onTapped: () => Get.to(
          //         () => WebViewScreen(
          //           url: "http://google.com",
          //           title: "Privacy preferences",
          //         ),
          //       ),
          //     ),
          //   ],
          // ),

          // /// Appearance
          // _sectionBox(
          //   context,
          //   title: "Appearance",
          //   children: [
          //     ThemeSettingsBottomSheetBox(),
          //   ],
          // ),

          // /// Payment
          // _sectionBox(
          //   context,
          //   children: [
          //     AccountItemBox(
          //       svgPath: AppImage.paymentIcon,
          //       label: "Payment",
          //       onTapped: () {},
          //     ),
          //   ],
          // ),

          /// Delete Account
          _sectionBox(
            context,
            children: [
              AccountItemBox(
                svgPath: AppImage.deleteIcon,
                label: "Delete account",
                avatarColor:
                    context.isDarkMode ? Colors.black : HexColor("#F9DEDE"),
                iconColor: context.isDarkMode ? context.blackColor : null,
                onTapped: () {
                  ref
                      .read(textControllersProvider.notifier)
                      .initializeTextController(
                    [
                      TextControllerStrings.deleteOtherReason,
                      TextControllerStrings.email,
                    ],
                  );
                  Get.toNamed(Routes.deleteAccountScreen);
                },
              ),
            ],
          ),

          /// Logout
          addVerticalSpacing(AppSpacing.medium),
          SwipeButton(
            width: 200,
            text: "",
            color: HexColor("#DADDE2"),
            onClick: () =>
                ref.read(accountSettingsProvider.notifier).openLogoutDialog(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconBuilder(
                  iconPath: AppImage.exitIcon,
                  color: ThemeColors.redColor,
                  size: 20.sp,
                ),
                addHorizontalSpacing(AppSpacing.medium),
                CustomText(
                  text: "Log out",
                  size: 16.sp,
                  weight: FontWeight.w600,
                  color: ThemeColors.redColor,
                ),
              ],
            ),
          ),
          addVerticalSpacing(AppSpacing.large),
        ],
      ),
    );
  }

  Widget _sectionBox(
    BuildContext context, {
    required List<Widget> children,
    String? title,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.large),
      child: AccountItemSessionBox(
        children: [
          if (title != null) ...[
            Row(
              children: [
                CustomText(
                  text: title,
                  color: context.textGreyColor,
                  size: 16.sp,
                ),
              ],
            ),
            addVerticalSpacing(AppSpacing.large),
          ],
          ...children,
        ],
      ),
    );
  }
}
