import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/core/local_data/local_data.dart';
import 'package:swipe/core/local_data/local_data_handler.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/constants/string_constants.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../data/state/profile_user_state.dart';
import '../../domain/view_model/notifier/profile_provider.dart';

class AlcoholSelectionView extends HookConsumerWidget {
  const AlcoholSelectionView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    UserProfileState userState = ref.watch(profileNotifierProvider);
    final state = ref.watch(authViewModelProvider);
    final notifier = ref.read(authViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () {
            Get.back();
          },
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
        actions: [
          CustomText(
            text: '3 / 7',
            fontFamily: "Lato",
            letterHeight: 1.1,
            weight: FontWeight.w500,
            letterSpacing: -1,
            size: 20.sp,
            color: context.textGreyColor,
          ).paddingOnly(
            right: Constants.pageHorizontalPadding,
          ),
        ],
      ),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            addVerticalSpacing(10),
            CustomText(
              text: "Do you smoke or \ndrink?",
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
                size: HelperFunctions.isTabletDevice(context) ? 12 : 14,
                color: context.textGreyColor,
              ),
            ),
            addVerticalSpacing(20),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: "Do you smoke?",
                      fontFamily: "Lato",
                      letterSpacing: -0.4,
                      size: HelperFunctions.isTabletDevice(context) ? 12 : 14,
                      color: context.blackColor,
                      weight: FontWeight.w600,
                    ),
                    CustomRadioSelectorBuilder(
                      items: alcohols,
                      activeItems: [userState.smoke ?? ""],
                      onSelected: (smoke) {
                        ref
                            .read(profileNotifierProvider.notifier)
                            .updateProfileState({
                          "smoke": smoke,
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: "Do you drink alcohol?",
                      fontFamily: "Lato",
                      letterSpacing: -0.4,
                      size: HelperFunctions.isTabletDevice(context) ? 12 : 14,
                      color: context.blackColor,
                      weight: FontWeight.w600,
                    ),
                    CustomRadioSelectorBuilder(
                      items: alcohols,
                      activeItems: [userState.alcohol ?? ""],
                      onSelected: (alcohol) {
                        ref
                            .read(
                          profileNotifierProvider.notifier,
                        )
                            .updateProfileState({
                          "alcohol": alcohol,
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwipeButton(
            width: 200,
            text: "Continue",
            textColor: context.buttonTextColor,
            textFontWeight: FontWeight.w600,
            loading: state.isUpdatingDrinkingSmoking,
            onClick: (userState.alcohol != null && userState.smoke != null)
                ? () {
                    _updateDrinkingSmoking(
                      context,
                      notifier: notifier,
                      drinking: userState.alcohol!,
                      smoking: userState.smoke!,
                    );
                    LocalDataHandler.storeData(
                      itemKey: LocalDataString.lastOnboardingPath,
                      data: Routes.relationshipSelectionScreen,
                    );
                  }
                : null,
          ),
          addVerticalSpacing(20),
        ],
      ).paddingSymmetric(horizontal: 20),
    );
  }

  void _updateDrinkingSmoking(
    BuildContext context, {
    required AuthViewModel notifier,
    required String drinking,
    required String smoking,
  }) async {
    await notifier.updateDrinkingSmoking(
      context,
      drinking: drinking,
      smoking: smoking,
    );
  }
}
