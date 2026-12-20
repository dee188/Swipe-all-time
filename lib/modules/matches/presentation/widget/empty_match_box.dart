import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/matches/view_model/match_view_model.dart';
// import 'package:swipe/modules/matches/view_model/matches_view_model.dart'; // <-- ensure the provider is imported

class EmptyMatchBox extends ConsumerWidget {
  const EmptyMatchBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(matchesViewModelProvider.notifier);

    Future<void> refreshView() async {
      Future.microtask(() => notifier.getMatches());
    }

    return RefreshIndicator(
      color: context.primaryColor,
      backgroundColor: context.whiteColor,
      onRefresh: refreshView,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          top: AppSpacing.xxLarge.h,
          bottom: AppSpacing.xxLarge.h,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              addVerticalSpacing(AppSpacing.xxLarge),
              IconBuilder(
                iconPath: AppImage.emptyChatIcon,
                size: 140.sp,
              ),
              addVerticalSpacing(AppSpacing.small),
              CustomText(
                text: "No match yet",
                size: 16.sp,
                weight: FontWeight.w600,
              ),
              addVerticalSpacing(AppSpacing.small),
              SizedBox(
                width: 244.w,
                child: CustomText(
                  text: "Your match will show here.",
                  size: 12.sp,
                  isCenter: true,
                  color: context.textGreyColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
