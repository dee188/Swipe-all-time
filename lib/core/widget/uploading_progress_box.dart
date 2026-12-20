import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../config/theme/app_theme.dart';
import '../../modules/authentication/views/widgets/themed_image_render.dart';
import '../utils/core_utils_exporter.dart';
import '../utils/providers/uploading_process_provider.dart';
import 'core_widget_exporter.dart';
import 'spacer.dart';

class UploadingProgressBox extends ConsumerWidget {
  const UploadingProgressBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final UploadState uploadState = ref.watch(uploadingProvider);
    Color borderColor = uploadState.type.name == "completed"
        ? HexColor("#5FC381")
        : uploadState.type.name == "failed"
            ? HexColor("#E26E6A")
            : HexColor("#FA9874");
    return DottedBorder(
      options: RoundedRectDottedBorderOptions(
        radius: Radius.circular(16),
        padding: EdgeInsets.zero,
        color: borderColor,
        strokeWidth: 1.5,
        dashPattern: [6, 0, 2, 3],
      ),
      child: Container(
        height: 264,
        width: 400.w,
        padding: EdgeInsets.symmetric(
          horizontal: 24,
        ),
        decoration: BoxDecoration(
          color: context.backgroundColor,
          borderRadius: BorderRadius.circular(
            16,
          ),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (uploadState.type == UploadingProgressType.uploading)
            const UploadingWidget(),
          if (uploadState.type == UploadingProgressType.completed)
            const UploadCompleteBox(),
          if (uploadState.type == UploadingProgressType.failed)
            const UploadFailedBox(),
        ]),
      ),
    );
  }
}

class UploadCompleteBox extends ConsumerWidget {
  const UploadCompleteBox({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final UploadState uploadState = ref.watch(uploadingProvider);

    return Column(children: [
      IconBuilder(
        iconPath: AppImage.completedIcon,
        size: 56,
        noColor: true,
      ),
      addVerticalSpacing(AppSpacing.large),
      CustomText(
        text: "File Uploaded!",
        weight: FontWeight.w600,
        color: HexColor("#1D2739"),
      ),
      addVerticalSpacing(AppSpacing.xSmall),
      CustomText(
        text: uploadState.fileName ?? "unknown",
        weight: FontWeight.w600,
        color: context.textGreyColor,
      ),
      addVerticalSpacing(AppSpacing.large),
      CustomTextButton(
        text: "Continue",
        onClick: () {
          Get.back();
        },
        color: ThemeColors.blueColor,
        weight: FontWeight.w600,
        textSize: 18,
      ),
    ]);
  }
}

class UploadFailedBox extends ConsumerWidget {
  const UploadFailedBox({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final UploadState uploadState = ref.watch(uploadingProvider);

    return Column(
      children: [
        IconBuilder(
          iconPath: AppImage.failedIcon,
          size: 56,
          noColor: true,
        ),
        addVerticalSpacing(AppSpacing.large),
        CustomText(
          text: "Failed to Upload",
          weight: FontWeight.w600,
          color: context.isDarkMode
              ? Colors.white.withValues(alpha: .4)
              : HexColor("#1D2739"),
        ),
        addVerticalSpacing(AppSpacing.xSmall),
        CustomText(
          text: uploadState.errorMessage ?? "Error message",
          weight: FontWeight.w600,
          color: context.textGreyColor,
        ),
        addVerticalSpacing(AppSpacing.large),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconBuilder(
              iconPath: AppImage.retryIcon,
              noColor: !context.isDarkMode,
              size: 20,
              color: context.isDarkMode ? Colors.white : null,
            ),
            addHorizontalSpacing(AppSpacing.small),
            CustomText(
              text: "Try Again",
              weight: FontWeight.w600,
              color: context.blackColor,
            ),
          ],
        ),
      ],
    );
  }
}

class UploadingWidget extends ConsumerWidget {
  const UploadingWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final UploadState uploadState = ref.watch(uploadingProvider);
    return Column(
      children: [
        IconBuilder(
          iconPath: ref.read(uploadingProvider.notifier).getUploadIcon(),
          size: 44.8,
          noColor: true,
        ),
        addVerticalSpacing(AppSpacing.large),
        RotatingImageLoader(
          imagePath: AppImage.loader,
          size: 50.h,
        ),
        // CustomText(
        //   text: "${uploadState.progress.toStringAsFixed(0)}%",
        //   size: 16,
        //   weight: FontWeight.w600,
        //   color: context.textGreyColor,
        // ),
        // addVerticalSpacing(AppSpacing.small),
        // LinearProgressIndicator(
        //   value: uploadState.progress / 100,
        //   minHeight: 6,
        //   backgroundColor: HexColor("#FCD2C2"),
        //   valueColor: AlwaysStoppedAnimation(
        //     context.secondaryColor,
        //   ),
        //   borderRadius: BorderRadius.circular(8),
        // ),
        addVerticalSpacing(AppSpacing.large),
        CustomText(
          text: "Uploading Document...",
          weight: FontWeight.w600,
          color: HexColor("#1D2739"),
        ),
        addVerticalSpacing(AppSpacing.xSmall),
        CustomText(
          text: uploadState.fileName ?? "unknown",
          weight: FontWeight.w600,
          color: context.textGreyColor,
        ),
      ],
    );
  }
}
