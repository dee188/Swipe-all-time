import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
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

class EthnicitySelectionView extends HookConsumerWidget {
  const EthnicitySelectionView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    UserProfileState userState = ref.watch(profileNotifierProvider);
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
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          addVerticalSpacing(10),
          CustomText(
            text: "What is your ethnicity?",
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
                  items: ethnicity2,
                  activeItems: [userState.ethnicityShort ?? ""],
                  onSelected: (ethnicityValue) {
                    ref
                        .read(
                      profileNotifierProvider.notifier,
                    )
                        .updateProfileState(
                      {"ethnicityShort": ethnicityValue},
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
          onClick: userState.ethnicityShort != null &&
                  userState.ethnicityShort!.isNotEmpty
              ? () {
                  // ref.read(onboardingPreferenceUpdateProvider({
                  //   "ethnicity": userState.ethnicityShort,
                  // }));
                  Get.toNamed(
                    Routes.relationshipTypeScreen,
                  );
                  LocalDataHandler.storeData(
                    itemKey: LocalDataString.lastOnboardingPath,
                    data: Routes.relationshipTypeScreen,
                  );
                }
              : null,
        ),
        addVerticalSpacing(20),
      ]).paddingSymmetric(horizontal: 20),
    );
  }
}
