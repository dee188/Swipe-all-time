import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/app_colors.dart';
import 'package:swipe/core/utils/assets_managment.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/goals/domain/model/goal_req_model.dart';
import 'package:swipe/modules/goals/domain/model/goals.dart';
import 'package:swipe/modules/goals/domain/model/single_goal_model.dart';
import 'package:swipe/modules/goals/domain/view_model/goal_view_model.dart';
import 'package:swipe/modules/goals/domain/view_model/goals_provider.dart';

class GoalBoxTopRightMenu extends ConsumerWidget {
  final SingleGoalModel singleGoalModel;
  final bool isMe;

  const GoalBoxTopRightMenu({
    super.key,
    required this.singleGoalModel,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalNotifier = ref.read(goalsViewModelProvider.notifier);
    final goalState = ref.watch(goalsViewModelProvider);
    final goalProvider = ref.read(goalsProvider.notifier);
    final String userId = HiveStorage.userId ?? "";

    final goal = singleGoalModel.goal?.firstOrNull;

    final alreadyJoined =
        (goalState.goals?.documents ?? const <GoalsDocument>[])
            .any((d) => d.userId == userId && d.id == goal!.id);

    return PopupMenuButton(
      color: context.backgroundColor,
      elevation: .5,
      itemBuilder: (context) {
        return [
          /// Share Goal
          PopupMenuItem(
            onTap: () {
              goalProvider.shareSingleGoal(context, singleGoalModel);
            },
            child: Row(
              children: [
                SvgPicture.asset(
                  AppImage.newShareIcon,
                  height: 20.h,
                  colorFilter: ColorFilter.mode(
                    context.textGreyColor,
                    BlendMode.srcIn,
                  ),
                ),
                addHorizontalSpacing(AppSpacing.xSmall),
                CustomText(
                  text: "Share via",
                  size: 15.sp,
                  weight: FontWeight.w500,
                ),
              ],
            ),
          ),

          /// Edit & Delete (if owner)
          if (isMe) ...[
            PopupMenuItem(
              onTap: () {
                goalProvider.openSingleEditScreen(singleGoalModel);
              },
              child: CustomText(
                text: "Edit",
                size: 15.sp,
                color: ThemeColors.primary,
                weight: FontWeight.w600,
              ),
            ),
            PopupMenuItem(
              onTap: () {
                goalProvider.openDeleteDialog(context, goal!.id!);
              },
              child: CustomText(
                text: "Delete",
                size: 15.sp,
                color: ThemeColors.redColor,
                weight: FontWeight.w600,
              ),
            ),
          ],

          /// Join (if not owner & not joined)
          if (!isMe && !alreadyJoined)
            PopupMenuItem(
              onTap: () {
                final newGoal = GoalRequestModel(
                  userId: userId,
                  title: goal?.title ?? '',
                  description: goal?.description ?? '',
                  type: goal?.type ?? '',
                  startDate: goal?.startDate ?? DateTime.now(),
                  endDate: goal?.endDate ??
                      DateTime.now().add(const Duration(days: 30)),
                  isReminderEnabled: goal?.isReminderEnabled ?? false,
                  reminderTime: goal?.reminderTime ?? "09:00",
                  frequency: goal?.frequency ?? 0,
                );

                goalNotifier.joinGoal(newGoal);
              },
              child: CustomText(
                text: "Join",
                size: 15.sp,
                weight: FontWeight.w600,
              ),
            ),

          /// Already joined
          if (alreadyJoined)
            PopupMenuItem(
              child: CustomText(
                text: "Already Joined",
                size: 15.sp,
                isItalic: true,
                weight: FontWeight.w400,
                color: ThemeColors.ashColor,
              ),
            ),
        ];
      },
      child: Icon(Icons.more_vert_outlined, color: context.ashColor),
    );
  }
}
