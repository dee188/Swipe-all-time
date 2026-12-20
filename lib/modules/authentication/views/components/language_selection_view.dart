import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/local_data_exporter.dart';
import 'package:swipe/core/utils/constants/string_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/data/state/profile_user_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';
import 'package:swipe/modules/profile/views/account_main/data/get_requests/providers/settings_get_preference_provider.dart';
import 'package:swipe/modules/profile/views/widgets/account_settings_widget_exporter.dart';

class LanguageSelectionView extends HookConsumerWidget {
  const LanguageSelectionView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    UserProfileState userState = ref.watch(profileNotifierProvider);
    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(actions: [
        SwipeButton(
          width: 70,
          text: "Skip",
          height: 43,
          outline: true,
          color: context.textGreyColor,
          fillColor: Colors.transparent,
          textColor: context.textGreyColor,
          onClick: () {
            Get.toNamed(
              Routes.communicationSelectionScreen,
            );
          },
        ).paddingOnly(
          right: Constants.pageHorizontalPadding,
        ),
      ]),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          addVerticalSpacing(10),
          CustomText(
            text: "What’s your love language?",
            fontFamily: "Lato",
            letterHeight: 1.1,
            weight: FontWeight.w700,
            letterSpacing: -1,
            size: HelperFunctions.isTabletDevice(context)
                ? 22
                : HelperFunctions.getItemSize(
                    38,
                    13,
                  ),
          ),
          addVerticalSpacing(10),
          SizedBox(
            width: 345.w,
            child: CustomText(
              text: "Feel free to pick more than one option.",
              fontFamily: "Lato",
              letterHeight: 1.3,
              letterSpacing: -0.4,
              size: HelperFunctions.isTabletDevice(context) ? 12 : 14,
              color: context.textGreyColor,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(children: [
                CustomRadioSelectorBuilder(
                  items: languages,
                  activeItems: [...?userState.loveLanguages],
                  onSelected: (language) {
                    ref
                        .read(
                      profileNotifierProvider.notifier,
                    )
                        .updateProfileState(
                      {"love_languages": language},
                    );
                  },
                ),
              ]),
            ),
          ),
        ]),
      ),
      bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
        SwipeButton(
          width: 200,
          text: "Continue",
          textColor: context.buttonTextColor,
          textFontWeight: FontWeight.w600,
          onClick: userState.loveLanguages != null &&
                  userState.loveLanguages!.isNotEmpty
              ? () {
                  ref
                      .read(settingsPreferenceProvider.notifier)
                      .updatePreferences({
                    SpecialSetting.loveLanguage: userState.loveLanguages,
                  });
                  // Get.toNamed(
                  //   Routes.communicationSelectionScreen,
                  // );
                  LocalDataHandler.storeData(
                    itemKey: LocalDataString.lastOnboardingPath,
                    data: Routes.communicationSelectionScreen,
                  );
                }
              : null,
        ).paddingSymmetric(horizontal: 20),
        addVerticalSpacing(20)
      ]),
    );
  }
}
