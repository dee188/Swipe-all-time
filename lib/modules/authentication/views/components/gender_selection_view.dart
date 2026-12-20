import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/local_data.dart';
import 'package:swipe/core/local_data/local_data_handler.dart';
import 'package:swipe/core/utils/constants/string_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/data/state/auth_state.dart';
import 'package:swipe/modules/authentication/data/state/profile_user_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';

class GenderSelectionView extends HookConsumerWidget {
  const GenderSelectionView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    UserProfileState userState = ref.watch(profileNotifierProvider);
    final state = ref.watch(authViewModelProvider);
    final notifier = ref.read(authViewModelProvider.notifier);
    ref.listen<AuthViewState>(authViewModelProvider, (prev, next) {
      // Only react when name process finishes
      if (prev?.isUpdatingGender == true && next.isUpdatingGender == false) {
        if (next.responseModel != null) {
          LocalDataHandler.storeData(
            itemKey: LocalDataString.lastOnboardingPath,
            data: Routes.uploadPictureScreen,
          );
          Get.toNamed(Routes.uploadPictureScreen);
        } else if (next.errorMessage != null) {
          ToastNotification.showCustomNotification(
            context,
            isSuccess: false,
            subTitle: next.errorMessage!,
            title: 'Error!',
          );

          // Clear the error message so it doesn’t repeat
          ref.read(authViewModelProvider.notifier).clearErrorMessage();
        }
      }
    });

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
              text: "How do you identify yourself?",
              fontFamily: "Lato",
              letterHeight: 1.1,
              weight: FontWeight.w700,
              letterSpacing: -1,
              size: HelperFunctions.isTabletDevice(context)
                  ? 22.sp
                  : HelperFunctions.getItemSize(
                      32.sp,
                      9.sp,
                    ),
            ),
            addVerticalSpacing(10),
            SizedBox(
              width: 345.w,
              child: CustomText(
                text: "Choose the option that describes you most accurately",
                fontFamily: "Lato",
                letterHeight: 1.3,
                size: HelperFunctions.isTabletDevice(context) ? 12 : 14,
                letterSpacing: -0.4,
                color: context.textGreyColor,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    CustomRadioSelectorBuilder(
                      items: genders,
                      activeItems: [userState.gender ?? ""],
                      onSelected: (gender) {
                        ref
                            .read(
                          profileNotifierProvider.notifier,
                        )
                            .updateProfileState({
                          "gender": gender,
                        });
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomText(
                          text: 'Show on your profile',
                          fontFamily: 'Lato',
                          size: HelperFunctions.isTabletDevice(context)
                              ? 12.sp
                              : 14.sp,
                          color: context.blackColor,
                        ),
                        Switch.adaptive(
                          value: userState.showOnProfile ?? false,
                          activeThumbColor: context.primaryColor,
                          onChanged: (val) {
                            ref
                                .read(profileNotifierProvider.notifier)
                                .updateProfileState({
                              'showOnProfile': val,
                            });
                          },
                        ),
                      ],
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
            loading: state.isUpdatingGender,
            textFontWeight: FontWeight.w600,
            onClick: userState.gender != null
                ? () {
                    _updateGender(
                      notifier: notifier,
                      gender: userState.gender!,
                      showGenderOnProfile: userState.showOnProfile ?? false,
                    );
                  }
                : null,
          ),
          addVerticalSpacing(20),
        ],
      ).paddingSymmetric(horizontal: 20.w),
    );
  }

  void _updateGender({
    required AuthViewModel notifier,
    required String gender,
    required bool showGenderOnProfile,
  }) async {
    await notifier.updateGender(
      gender: gender,
      showGenderOnProfile: showGenderOnProfile,
    );
  }
}
