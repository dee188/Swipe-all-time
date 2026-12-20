import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/core/local_data/local_data.dart';
import 'package:swipe/core/local_data/local_data_handler.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/modules/authentication/data/state/auth_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/local_data/text_controller_constants.dart';
import '../../../../core/utils/constants/string_constants.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../data/state/profile_user_state.dart';
import '../../domain/view_model/notifier/text_controllers.dart';
import '../../domain/view_model/notifier/profile_provider.dart';

class EssentialSelectionView extends HookConsumerWidget {
  const EssentialSelectionView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authViewModelProvider);
    final notifier = ref.read(authViewModelProvider.notifier);

    TextEditingController occupationCtrl = ref
        .watch(
          textControllersProvider.notifier,
        )
        .getTextController(
          TextControllerStrings.occupation,
        );
    TextEditingController otherEducationCtrl = ref
        .watch(
          textControllersProvider.notifier,
        )
        .getTextController(
          TextControllerStrings.otherEducation,
        );
    UserProfileState userState = ref.watch(profileNotifierProvider);
    final canProceed = ref.watch(essentialsCanProceedProvider);

    ref.listen<AuthViewState>(authViewModelProvider, (prev, next) {
      // Only react when essential process finishes
      if (prev?.isUpdatingHOE == true && next.isUpdatingHOE == false) {
        if (next.responseModel != null) {
          Get.toNamed(Routes.genderSelectionScreen);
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
      resizeToAvoidBottomInset: false,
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
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                addVerticalSpacing(10),
                CustomText(
                  text: "Help us narrow your match.",
                  fontFamily: "Lato",
                  letterHeight: 1.1,
                  weight: FontWeight.w700,
                  letterSpacing: -1,
                  size: HelperFunctions.isTabletDevice(context)
                      ? 22.sp
                      : HelperFunctions.getItemSize(
                          38.sp,
                          13.sp,
                        ),
                ),
                addVerticalSpacing(10),
                SizedBox(
                  width: 330.w,
                  child: CustomText(
                    text: "Fill in the essential details below.",
                    fontFamily: "Lato",
                    letterHeight: 1.3,
                    size: HelperFunctions.isTabletDevice(context) ? 12 : 14,
                    color: context.textGreyColor,
                  ),
                ),
                addVerticalSpacing(20),
                CustomLabelDropDown(
                  hintText: "Height",
                  selectedText: userState.height,
                  labelText: "What’s your height",
                  onChange: (item) {
                    ref
                        .read(profileNotifierProvider.notifier)
                        .updateProfileState({
                      "height": item,
                    });
                  },
                  items: possibleHumanHeights,
                ),
                addVerticalSpacing(20),
                CustomLabelTextField(
                  hintText: "Occupation",
                  labelText: "What’s your occupation?",
                  textCtrl: occupationCtrl,
                  onChange: (val) {
                    ref.invalidate(
                      essentialsCanProceedProvider,
                    );
                  },
                ),
                addVerticalSpacing(20),
                CustomLabelDropDown(
                  hintText: "Education",
                  selectedText: userState.educationLevel,
                  labelText: "What’s your education level?",
                  onChange: (item) {
                    ref
                        .read(
                      profileNotifierProvider.notifier,
                    )
                        .updateProfileState(
                      {"educationLevel": item},
                    );
                  },
                  items: educationLevel,
                ),
                if (userState.educationLevel ==
                    "Other (e.g., Nursing, Law, Medicine)") ...[
                  12.verticalSpace,
                  CustomLabelTextField(
                    hintText: "e.g., Nursing, Law, Medicine",
                    textCtrl: otherEducationCtrl,
                  ),
                ],
                addVerticalSpacing(10),
              ],
            ),
            Column(
              children: [
                SwipeButton(
                  width: 200,
                  text: "Continue",
                  textColor: context.buttonTextColor,
                  loading: state.isUpdatingHOE,
                  textFontWeight: FontWeight.w600,
                  onClick: canProceed
                      ? () {
                          ref.read(globalBuildContextProvider.notifier).state =
                              context;
                          bool isOthers = userState.educationLevel ==
                              "Other (e.g., Nursing, Law, Medicine)";
                          if (isOthers &&
                              otherEducationCtrl.text.trim().isEmpty) {
                            ToastNotification.showSimpleNotification(
                              title: "Field can't be empty",
                            );
                            return;
                          }

                          _updateHOE(
                            context,
                            notifier: notifier,
                            education: isOthers
                                ? otherEducationCtrl.text.trim()
                                : userState.educationLevel!,
                            height: userState.height!,
                            occupation: occupationCtrl.text.trim(),
                          );
                          LocalDataHandler.storeData(
                            itemKey: LocalDataString.lastOnboardingPath,
                            data: Routes.genderSelectionScreen,
                          );
                        }
                      : null,
                ),
                addVerticalSpacing(40),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _updateHOE(
    BuildContext context, {
    required AuthViewModel notifier,
    required String education,
    required String height,
    required String occupation,
  }) async {
    await notifier.updateHOE(
      context,
      education: education,
      height: height,
      occupation: occupation,
    );
  }
}

final essentialsCanProceedProvider = Provider<bool>((ref) {
  final userState = ref.watch(profileNotifierProvider);
  final occupationText = ref
      .watch(textControllersProvider.notifier)
      .getTextController(
        "occupation",
      )
      .text;

  return userState.educationLevel != null &&
      userState.height != null &&
      occupationText.isNotEmpty;
});
