import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/local_data/text_controller_constants.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../../authentication/domain/view_model/notifier/text_controllers.dart';
import '../account_settings/account_settings_provider.dart';
import 'account_widgets_exporter.dart';

class AccountSettingsView extends ConsumerWidget {
  const AccountSettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: SingleChildScrollView(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            addVerticalSpacing(10),
            CustomText(
              text: "Account settings",
              color: context.textBlackColor,
              weight: FontWeight.w700,
              size: 38,
              fontFamily: "Lato",
            ),
            addVerticalSpacing(20),
            AccountItemSessionBox(children: [
              AccountItemBox(
                svgPath: AppImage.appearanceIcon,
                label: "Appearance",
                iconColor: context.blackColor,
                avatarColor: context.isDarkMode ? Colors.black : null,
                onTapped: () {
                  ref
                      .read(
                        accountSettingsProvider.notifier,
                      )
                      .openThemeBottomSheet();
                },
              ),
              addVerticalSpacing(15),
              AccountItemBox(
                svgPath: AppImage.notificationIcon,
                label: "Notifications",
                iconColor: context.isDarkMode ? context.blackColor : null,
                avatarColor: context.isDarkMode ? Colors.black : null,
                onTapped: () {
                  Get.toNamed(
                    Routes.notificationSettingsScreen,
                  );
                },
              ),
              addVerticalSpacing(15),
              AccountItemBox(
                svgPath: AppImage.preferencesIcon,
                label: "Preferences",
                iconColor: context.isDarkMode ? context.blackColor : null,
                avatarColor: context.isDarkMode ? Colors.black : null,
                onTapped: () {
                  Get.toNamed(
                    Routes.preferencesSettingsScreen,
                  );
                },
              ),
            ]),
            addVerticalSpacing(20),
            AccountItemSessionBox(children: [
              AccountItemBox(
                svgPath: AppImage.paymentIcon,
                label: "Payment",
                iconColor: context.isDarkMode ? context.blackColor : null,
                avatarColor: context.isDarkMode ? Colors.black : null,
                onTapped: () {},
              ),
              // addVerticalSpacing(15),
              // AccountItemBox(
              //   svgPath: AppImage.privacyIcon,
              //   label: "Privacy settings",
              //   iconColor: context.isDarkMode ? context.blackColor : null,
              //   avatarColor: context.isDarkMode ? Colors.black : null,
              //   onTapped: () {
              //     Get.toNamed(
              //       Routes.privacySettingsScreen,
              //     );
              //   },
              // ),
            ]),
            addVerticalSpacing(20),
            AccountItemSessionBox(children: [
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
                      TextControllerStrings.email
                    ],
                  );

                  Get.toNamed(
                    Routes.deleteAccountScreen,
                  );
                },
              ),
            ]),
            addVerticalSpacing(30),
          ]),
        ),
      ),
    );
  }
}
