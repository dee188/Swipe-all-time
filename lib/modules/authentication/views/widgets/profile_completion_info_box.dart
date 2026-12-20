import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/responsive_helper.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

class ProfileCompletionInfoBox extends ConsumerWidget {
  final BoxConstraints? constraints;

  const ProfileCompletionInfoBox({
    super.key,
    this.constraints,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileViewModelProvider);
    final userData = profileState.userProfileModel?.data?.first;
    final isLoading = profileState.isFetchingProfile;
    final completion = int.tryParse(userData?.profileCompletion ?? '0') ?? 0;
    final isComplete = completion >= 100;

    // Don't show if complete
    if (isComplete) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, localConstraints) {
        // Use provided constraints or local constraints
        final effectiveConstraints = constraints ?? localConstraints;
        final availableWidth = effectiveConstraints.maxWidth;

        // Calculate responsive sizes
        final containerHeight = ResponsiveHelper.isMobile(availableWidth)
            ? 1.sh * .18
            : ResponsiveHelper.getResponsiveHeight(1.sh, 0.15,
                min: 120, max: 180);

        final horizontalPadding = ResponsiveHelper.getResponsivePadding(
          availableWidth,
          multiplier: 1.0,
        );

        final progressBarWidth = ResponsiveHelper.isMobile(availableWidth)
            ? 172.w
            : availableWidth * 0.4;

        return Container(
          height: containerHeight,
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 10.h,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              ResponsiveHelper.getResponsiveBorderRadius(availableWidth, 6),
            ),
            color: context.isDarkMode
                ? context.primaryColor
                : context.secondaryColor.withValues(alpha: .4),
          ),
          child: Column(
            children: [
              _buildCloseButton(context, ref, availableWidth),
              addVerticalSpacing(AppSpacing.medium),
              CustomText(
                text: "$completion% complete",
                weight: FontWeight.w700,
                size:
                    ResponsiveHelper.getResponsiveFontSize(availableWidth, 16),
                color: context.blackColor,
              ),
              addVerticalSpacing(AppSpacing.small),
              if (!isLoading)
                _buildProgressBar(context, completion, progressBarWidth),
              addVerticalSpacing(AppSpacing.small),
              _buildMessage(context, availableWidth),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCloseButton(
      BuildContext context, WidgetRef ref, double availableWidth) {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onTap: () {
          ref
              .read(profileViewModelProvider.notifier)
              .updateState(context, data: {
            "hideCompletionBox": true,
          });
        },
        child: CircleAvatar(
          radius: HelperFunctions.getItemSize(16, 4),
          backgroundColor: context.greyColor,
          child: Icon(
            Icons.close,
            size: 14.sp,
            color: context.blackColor,
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context, int completion, double width) {
    return SizedBox(
      width: width,
      child: LinearProgressIndicator(
        value: completion / 100,
        minHeight: 10.h,
        borderRadius: BorderRadius.circular(10),
        backgroundColor: context.purpleColor.withValues(alpha: 0.3),
        valueColor: AlwaysStoppedAnimation(context.purpleColor),
      ),
    );
  }

  Widget _buildMessage(BuildContext context, double availableWidth) {
    final messageWidth = ResponsiveHelper.isMobile(availableWidth)
        ? 1.sw * .6
        : availableWidth * 0.7;

    return SizedBox(
      width: messageWidth,
      child: CustomText(
        text: "You are close to making your profile visible to top users.",
        size: ResponsiveHelper.getResponsiveFontSize(availableWidth, 12),
        isCenter: true,
        letterHeight: 1.3,
        color:
            context.isDarkMode ? context.secondaryColor : context.violetColor,
      ),
    );
  }
}
