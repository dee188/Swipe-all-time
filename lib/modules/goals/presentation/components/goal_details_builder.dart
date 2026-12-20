import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/core/widget/swipe_button.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/goals/domain/model/goals.dart';
import 'package:swipe/modules/goals/presentation/components/join_goal_screen.dart';

class GoalsDetailsBuilder extends ConsumerWidget {
  final GoalsDocument goal;
  const GoalsDetailsBuilder({
    super.key,
    required this.goal,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // final notifier = ref.watch(goalsViewModelProvider.notifier);
    final userId = HiveStorage.userId ?? '';
    final bool isOwner = goal.userId == userId;

    final joined = goal.participantsCount ?? 0;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: context.whiteColor,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: context.ashColor.withValues(alpha: .2),
          width: .5.w,
        ),
        boxShadow: [
          BoxShadow(
            color: context.ashColor.withValues(alpha: .02),
            blurRadius: 5,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row (title + heart icon)
          Row(
            children: [
              Expanded(
                child: CustomText(
                  text: goal.title ?? "",
                  fontFamily: "Lato",
                  color: context.blackColor,
                  size: 20.sp,
                  weight: FontWeight.w600,
                ),
              ),
              ThemedImage(
                lightImage: AppImage.doubleHeartBlackIcon,
                darkImage: AppImage.doubleHeartWhiteIcon,
                height: 22,
              ),
            ],
          ),
          addVerticalSpacing(8),

          // Date range if available
          if (goal.startDate != null || goal.endDate != null)
            CustomText(
              text: _dateRange(goal.startDate, goal.endDate),
              color: HexColor('#A786BE'),
              fontFamily: 'Lato',
              size: 13.sp,
              weight: FontWeight.w400,
            ),

          addVerticalSpacing(10),

          // Description
          if ((goal.description ?? '').isNotEmpty)
            CustomText(
              text: goal.description!,
              color: context.ashColor,
              fontFamily: "Lato",
              size: 14.sp,
              weight: FontWeight.w400,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              letterSpacing: 0.1,
              letterHeight: 1.35,
            ),

          addVerticalSpacing(16),

          // Participants row + Join/Edit button
          Row(
            children: [
              Icon(
                Icons.group,
                size: 18.sp,
                color: context.primaryColor,
              ),
              addHorizontalSpacing(6),
              CustomText(
                text: joined > 0 ? "$joined joined" : "Be the first to join",
                color: context.primaryColor,
                fontFamily: "Lato",
                size: 14.sp,
                weight: FontWeight.w600,
              ),
              const Spacer(),
              SwipeButton(
                width: 120,
                text: isOwner ? "Edit" : "Join",
                textColor: context.whiteColor,
                onClick: () {
                  if (isOwner) {
                    Get.toNamed(
                      Routes.createGoalScreen,
                      arguments: {"mode": "edit", "goal": goal},
                    );
                  } else {
                    ref.read(globalBuildContextProvider.notifier).state =
                        context;

                    // final joinRequest = GoalRequestModel(
                    //   userId: userId,
                    //   title: goal.title ?? '',
                    //   description: goal.description ?? '',
                    //   type: goal.type ?? 'Free',
                    //   startDate: goal.startDate ?? DateTime.now(),
                    //   endDate: goal.endDate ??
                    //       DateTime.now().add(const Duration(days: 30)),
                    //   isReminderEnabled: goal.isReminderEnabled ?? false,
                    //   reminderTime: goal.reminderTime,
                    //   frequency: goal.frequency ?? 0,
                    // );

                    // notifier.joinGoal(joinRequest);
                    Get.to(
                      () => GoalJoinedScreen(
                        goal: goal,
                        participants: ["https://placekitten.com/200/200"],
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _dateRange(DateTime? a, DateTime? b) {
    final f = DateFormat("MMM dd, y");
    if (a == null && b == null) return '';
    if (a != null && b == null) return f.format(a);
    if (a == null && b != null) return f.format(b);
    return "${f.format(a!)} - ${f.format(b!)}";
  }
}
