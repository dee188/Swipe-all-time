import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/liveliness/riverpod/liveliness_provider.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';

class FaceVerificationPreviewView extends ConsumerWidget {
  const FaceVerificationPreviewView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final captureState = ref.watch(captureProvider);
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
            addVerticalSpacing(AppSpacing.small),
            CustomText(
              text: "Take a selfie",
              size: 38,
              weight: FontWeight.w600,
              fontFamily: "Lato",
            ),
            addVerticalSpacing(AppSpacing.xSmall),
            CustomText(
              text: "We will compare this with your document.",
              size: 16,
              color: ThemeColors.textGreyColor,
            ),
            addVerticalSpacing(AppSpacing.xLarge),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 320.sp,
                  width: 320.sp,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(300),
                      border: Border.all(
                        color: HexColor("#605F5F"),
                        width: 8,
                      )),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(300),
                    child: Image.file(
                      File(captureState.capturedFaces!.last.path),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
            addVerticalSpacing(AppSpacing.xLarge),
            Align(
              alignment: Alignment.center,
              child: CustomText(
                text: "Make sure your entire face is visible.",
                size: 16,
                color: ThemeColors.textGreyColor,
              ),
            ),
            addVerticalSpacing(AppSpacing.xLarge),
            SwipeButton(
              width: 200,
              text: "Submit",
              onClick: () {},
            ),
            addVerticalSpacing(AppSpacing.medium),
            SwipeButton(
              width: 200,
              text: "Retake Photo",
              outline: true,
              onClick: () {
                ref.read(captureProvider.notifier).retakeCapture();
              },
            ),
            addVerticalSpacing(AppSpacing.xLarge),
          ]),
        ),
      ),
    );
  }
}
