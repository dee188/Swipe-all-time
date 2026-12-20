import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/local_data/local_data_exporter.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../data/state/profile_user_state.dart';
import '../../../../core/utils/constants/string_constants.dart';
import '../../domain/view_model/notifier/profile_provider.dart';

class SmokeSelectionView extends HookConsumerWidget {
  const SmokeSelectionView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    UserProfileState userState = ref.watch(profileNotifierProvider);
    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(actions: [
        SwipeButton(
          width: context.isSmallDevice ? 60 : 70,
          text: "Skip",
          height: context.isSmallDevice ? 33 : 43,
          outline: true,
          color: context.textGreyColor,
          fillColor: Colors.transparent,
          textColor: context.textGreyColor,
          onClick: () {
            Get.toNamed(
              Routes.interestSelectionScreen,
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
            text: "Do you smoke?",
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
              text: "This will appear on your profile",
              fontFamily: "Lato",
              letterHeight: 1.3,
              letterSpacing: -0.4,
              color: context.textGreyColor,
              size: HelperFunctions.isTabletDevice(context) ? 12 : 14,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(children: [
                CustomRadioSelectorBuilder(
                  items: alcohols,
                  activeItems: [userState.smoke ?? ""],
                  onSelected: (smoke) {
                    ref
                        .read(
                      profileNotifierProvider.notifier,
                    )
                        .updateProfileState(
                      {"smoke": smoke},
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
          onClick: userState.smoke != null
              ? () {
                  // ref.read(onboardingPreferenceUpdateProvider({
                  //   "smoking": userState.smoke,
                  // }));
                  Get.toNamed(
                    Routes.interestSelectionScreen,
                  );

                  LocalDataHandler.storeData(
                    itemKey: LocalDataString.lastOnboardingPath,
                    data: Routes.interestSelectionScreen,
                  );
                }
              : null,
        ),
        addVerticalSpacing(20),
      ]).paddingSymmetric(horizontal: 20),
    );
  }
}
