import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/upload_provider.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/components/face_liveness_widget.dart';
import 'package:swipe/modules/profile/views/widgets/verification_widget_exporter.dart';

class VerificationMainView extends HookConsumerWidget {
  const VerificationMainView({super.key});

  Future<void> _handleLivenessVerification(
      BuildContext context, WidgetRef ref) async {
    try {
      // Step 1: Launch face liveness detection
      final result = await FaceLiveness.show(
        context,
        config: LivenessConfig(
          title: 'Verify Your Identity',
          timeoutSeconds: 30,
          primaryColor: context.primaryColor,
          requiredGestures: const [
            LivenessGesture.blink,
            LivenessGesture.mouthOpen,
            LivenessGesture.headShake,
          ],
        ),
      );

      if (!context.mounted) return;

      if (result == null || result.status != LivenessResultStatus.success) {
        // User cancelled or failed
        ToastNotification.showSimpleNotification(
          title: result?.message ?? 'Verification cancelled',
        );
        return;
      }

      // Step 2: Validate captured image
      if (result.capturedImage == null) {
        ToastNotification.showSimpleNotification(
          title: 'No image captured',
        );
        return;
      }

      // Show loading
      HelperFunctions.openBottomSheetLoader(
        'Uploading Verification',
        'Please wait while we upload your verification...',
      );

      try {
        // Step 3: Upload captured image to AppWrite
        final uploadNotifier = ref.read(uploadProvider.notifier);
        final uploadResult = await uploadNotifier.uploadToAppWrite(
          files: [XFile(result.capturedImage!.path)],
          bucketId: 'user-photos', // Using existing user photos bucket
        );

        if (uploadResult == null || uploadResult['\$id'] == null) {
          if (context.mounted) {
            Get.close(1); // Close loading sheet
            ToastNotification.showSimpleNotification(
              title: 'Failed to upload verification image',
            );
          }
          return;
        }

        final fileId = uploadResult['\$id'] as String;

        // Step 4: Submit to backend verification API
        final profileVM = ref.read(profileViewModelProvider.notifier);
        await profileVM.uploadVerification(
          photoIds: [fileId],
          videoIds: [],
        );

        if (context.mounted) {
          Get.close(1); // Close loading sheet
        }
      } catch (e) {
        log.e('Upload verification error: $e');
        if (context.mounted) {
          Get.close(1); // Close loading sheet
          ToastNotification.showSimpleNotification(
            title: 'Failed to upload verification: $e',
          );
        }
      }
    } catch (e) {
      log.e('Liveness verification error: $e');
      if (context.mounted) {
        ToastNotification.showSimpleNotification(
          title: 'Verification failed: $e',
        );
      }
    }
  }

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
      bottomNavigationBar: Container(
        padding: EdgeInsets.only(
          left: Constants.pageHorizontalPadding,
          right: Constants.pageHorizontalPadding,
          bottom: AppSpacing.xLarge,
        ),
        child: SwipeButton(
          width: 200,
          text: "Get started",
          onClick: () => _handleLivenessVerification(context, ref),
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
            addVerticalSpacing(AppSpacing.large),
            CustomText(
              text: "Verify Identity",
              size: 38.sp,
              weight: FontWeight.w700,
              fontFamily: "Lato",
            ),
            addVerticalSpacing(AppSpacing.small),
            CustomText(
              text:
                  "Verifying your identity helps us create a safer and more trustworthy community on Swipe. By completing this quick process, you'll gain a verified badge on your profile, increasing your credibility and making connections more secure.",
              color: context.textGreyColor,
            ),
            addVerticalSpacing(AppSpacing.xLarge),
            VerificationItemBox(
              svgPath: AppImage.facialVerificationIcon,
              title: "Facial Verification",
              subTitle:
                  "Look directly into the camera and follow the prompts to take a clear photo of your face.",
            ),
          ],
        ),
      ),
    );
  }
}
