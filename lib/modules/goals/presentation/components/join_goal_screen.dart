import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/assets_managment.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/core/widget/swipe_button.dart';
import 'package:swipe/modules/goals/domain/model/goals.dart';
import 'package:swipe/modules/goals/domain/view_model/goal_view_model.dart';
import 'package:swipe/modules/goals/domain/view_model/goals_provider.dart';

class GoalJoinedScreen extends HookConsumerWidget {
  final GoalsDocument goal;
  final List<String> participants;

  const GoalJoinedScreen({
    super.key,
    required this.goal,
    required this.participants,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(goalsProvider.notifier);
    final state = ref.watch(goalsViewModelProvider);
    final isTablet = HelperFunctions.isTabletDevice(context);

    final joined = useState(true);

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        backgroundColor: context.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: SvgPicture.asset(AppImage.mainBackIcon),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: SvgPicture.asset(AppImage.newShareIcon),
            onPressed: () {
              HelperFunctions.shareItem(
                isFile: false,
                item: goal.id,
                description: goal.title ?? "",
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Creator row
            addVerticalSpacing(10),
            Row(
              children: [
                CircleAvatar(
                  radius: 22.r,
                  backgroundColor: context.borderColor,
                  child: ClipOval(
                    child: goal.profileImg != null
                        ? SwipeImageWidget(
                            imageUrl: goal.profileImg!,
                            allowFullScreen: true,
                            usePlaceholder: true,
                          )
                        : SvgPicture.asset(
                            AppImage.imagePlaceHolder,
                            height: 18.h,
                          ),
                  ),
                ),
                addHorizontalSpacing(10.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.title ?? "Unknown Creator",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
                        color: context.textBlackColor,
                      ),
                    ),
                    Text(
                      "Creator",
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: context.ashColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            addVerticalSpacing(16),

            // Title
            Text(
              goal.title ?? "",
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: isTablet ? 18.sp : 20.sp,
                color: context.textBlackColor,
              ),
            ),
            addVerticalSpacing(12),

            // Description
            Text(
              goal.description ?? "",
              style: TextStyle(
                fontSize: 14.sp,
                height: 1.5,
                color: context.ashColor,
              ),
            ),
            addVerticalSpacing(20),

            // Participants row
            Row(
              children: [
                _AvatarStack(urls: participants),
                addHorizontalSpacing(8),
                Text(
                  "+ You joined",
                  style: TextStyle(
                    color: context.primaryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.sp,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 16, color: Colors.deepPurple),
                    addHorizontalSpacing(6),
                    Text(
                      _dateRange(goal.startDate, goal.endDate),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                )
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 20.w,
          vertical: 16.h,
        ),
        child: SwipeButton(
          text: joined.value ? "Joined" : "Join",
          width: 1.sw,
          loading: state.isJoining,
          onClick: () {
            joined.value = !joined.value;
            notifier.joinGoal(context, goal.id!);
          },
        ),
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

class _AvatarStack extends StatelessWidget {
  final List<String> urls;
  const _AvatarStack({required this.urls});

  @override
  Widget build(BuildContext context) {
    final size = 30.w;
    return SizedBox(
      width: urls.isEmpty ? size : size + (urls.length - 1) * (size * .6),
      height: size,
      child: Stack(
        children: [
          for (int i = 0; i < urls.length; i++)
            Positioned(
              left: i * size * .4,
              child: CircleAvatar(
                radius: size / 2.2,
                backgroundColor: context.whiteColor,
                child: ClipOval(
                  child: SwipeImageWidget(
                    imageUrl: urls[i],
                    usePlaceholder: true,
                  ),
                ),
              ),
            ),
          if (urls.isEmpty)
            CircleAvatar(
              radius: size / 2,
              backgroundColor: context.backgroundColor,
              child: Icon(
                Icons.person,
                color: context.textGreyColor,
                size: size * .4,
              ),
            ),
        ],
      ),
    );
  }
}
