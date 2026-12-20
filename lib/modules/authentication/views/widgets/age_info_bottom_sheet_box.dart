import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/core/local_data/local_data.dart';
import 'package:swipe/core/local_data/local_data_handler.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../domain/view_model/notifier/date_picker.dart';

class AgeInfoBottomSheetBox extends HookConsumerWidget {
  final int userAge;
  const AgeInfoBottomSheetBox({
    super.key,
    required this.userAge,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authViewModelProvider);
    final notifier = ref.read(authViewModelProvider.notifier);

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              AppImage.cakeSvg,
              height: context.isSmallDevice ? 105 : 125,
            ),
            addVerticalSpacing(5),
            CustomText(
              text: "You are $userAge years old?",
              size: HelperFunctions.isTabletDevice(context)
                  ? 16.sp
                  : context.isSmallDevice
                      ? 21.sp
                      : 24.sp,
              fontFamily: "Lato",
              color: context.blackColor,
              weight: FontWeight.w700,
            ),
            addVerticalSpacing(5),
            SizedBox(
              width: 284.w,
              child: CustomText(
                text:
                    "Ensure that the age is correct. Let’s \nkeep this community authentic.",
                size: HelperFunctions.isTabletDevice(context)
                    ? 12.sp
                    : context.isSmallDevice
                        ? 14.sp
                        : 16.sp,
                color: context.ashColor,
                isCenter: true,
                letterSpacing: -1,
              ),
            ),
          ],
        ).paddingSymmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        addVerticalSpacing(5),
        Column(
          children: [
            addVerticalSpacing(AppSpacing.large),
            if (userAge < 18)
              CustomText(
                text: "You must be at least 18 years old.",
                size: 16,
                isItalic: true,
                color: ThemeColors.redColor,
              )
            else
              SwipeButton(
                width: 300.w,
                text: "Yes",
                textColor: context.buttonTextColor,
                loading: state.isUpdatingDOB,
                onClick: () {
                  final dateInfo = ref.read(datePickerProvider);

                  _updateDOB(
                    context,
                    notifier: notifier,
                    dateOfBirth:
                        DateFormat("yyyy-MM-dd").format(dateInfo.selectedDate!),
                  );
                  LocalDataHandler.storeData(
                    itemKey: LocalDataString.lastOnboardingPath,
                    data: Routes.essentialSelectionScreen,
                  );
                },
              ),
            addVerticalSpacing(context.isSmallDevice ? 15.sp : 20.sp),
            CustomTextButton(
              text: "Edit Age",
              textSize: 16.sp,
              weight: FontWeight.w600,
              color: context.violetColor,
              onClick: () {
                Get.back();
              },
            ),
            addVerticalSpacing(context.isSmallDevice ? 10.sp : 20.sp),
          ],
        ),
      ],
    );
  }
}

void _updateDOB(
  BuildContext context, {
  required AuthViewModel notifier,
  required String dateOfBirth,
}) async {
  await notifier.updateDOB(
    context,
    dateOfBirth: dateOfBirth,
  );
}
