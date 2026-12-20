import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/route/deep_link_request_model.dart';
import 'package:swipe/config/route/deep_link_service.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/goals/domain/model/goal_req_model.dart';
import 'package:swipe/modules/goals/domain/model/single_goal_model.dart';
import 'package:swipe/modules/goals/domain/view_model/goal_view_model.dart';
import 'package:swipe/modules/goals/domain/view_model/goals_provider.dart';
import 'package:swipe/modules/profile/view_model/insight_view_model.dart';

class GoalDetailsView extends HookConsumerWidget {
  const GoalDetailsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // -----------------------------
    // STATE & PROVIDERS
    // -----------------------------
    final profileState = ref.watch(insightViewModelProvider);
    final notifier = ref.read(insightViewModelProvider.notifier);
    final goalState = ref.watch(goalsViewModelProvider);
    final goalVm = ref.read(goalsViewModelProvider.notifier);
    final uiState = ref.watch(goalsProvider);

    // local goalId state
    final goalId = useState<String?>(null);

    // -----------------------------
    // LOAD ARGUMENT GOAL
    // -----------------------------
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final args = Get.arguments;

        if (args is Map<String, dynamic>) {
          goalId.value = args["goalId"];
          if (goalId.value != null) {
            ref
                .read(goalsProvider.notifier)
                .getSingleGoalDetails(goalId.value!);
          }
        }
      });
      return null;
    }, []);

    // -----------------------------
    // STATE VARIABLES
    // -----------------------------
    final loading = uiState.isFetchGoalDetails || uiState.isLoading;
    final isLoadingUserInfo = profileState.isFetchingProfileStats;
    final SingleGoalModel? singleGoal = uiState.singleGoal;
    final goal = singleGoal?.goal?.firstOrNull;

    // -----------------------------
    // FETCH CREATOR PROFILE
    // -----------------------------
    useEffect(() {
      Future.microtask(() {
        if (goal?.userId != null) {
          notifier.fetchOtherProfileStats(userId: goal!.userId!);
        }
      });
      return null;
    }, [goal?.userId]);

    // -----------------------------
    // LOADING STATE
    // -----------------------------
    if (goal == null || loading) {
      return Scaffold(
        backgroundColor: context.backgroundColor,
        body: Center(
          child: RotatingImageLoader(
            imagePath: AppImage.loader,
            size: 40,
          ),
        ),
      );
    }

    final appUserId = HiveStorage.userId;
    final isCreator = goal.userId == appUserId;
    final isTablet = HelperFunctions.isTabletDevice(context);

    // -----------------------------
    // UI
    // -----------------------------
    return Scaffold(
      backgroundColor: context.backgroundColor,
      bottomNavigationBar: Container(
        color: context.backgroundColor,
        padding: const EdgeInsets.only(
          left: Constants.pageHorizontalPadding,
          right: Constants.pageHorizontalPadding,
          bottom: 20,
        ),
        child: SwipeButton(
          width: double.infinity,
          text: isCreator ? "Edit Goal" : "Join",
          loading: goalState.isJoining,
          onClick: () {
            if (isCreator) {
              Get.toNamed(
                Routes.createGoalScreen,
                arguments: {
                  "mode": "edit",
                  "goal": goal,
                },
              );
            } else {
              goalVm.joinGoal(
                GoalRequestModel(
                  userId: appUserId,
                  title: goal.title!,
                  description: goal.description ?? "",
                  type: goal.type ?? "",
                  startDate: goal.startDate!,
                  endDate: goal.endDate!,
                  isReminderEnabled: goal.isReminderEnabled ?? false,
                  reminderTime: goal.reminderTime ?? "09:00",
                  frequency: goal.frequency ?? 0,
                ),
              );
            }
          },
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ▪️ TOP BAR (Back + Share)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _circleButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        onTap: () => Get.back(),
                      ),
                      _circleButton(
                        child: SvgPicture.asset(
                          AppImage.newShareIcon,
                          height: 20.h,
                          colorFilter: ColorFilter.mode(
                            context.textGreyColor,
                            BlendMode.srcIn,
                          ),
                        ),
                        onTap: () async {
                          try {
                            HelperFunctions.showPageLoader(context);

                            final request = DeepLinkRequestModel(
                              id: goal.id ?? '',
                              type: 'GOAL',
                              title: goal.title ?? 'Swipe Goal',
                              description:
                                  goal.description ?? 'Join me on this goal!',
                              imageUrl: goal.profileImg,
                            );

                            await DeepLinkingHandler.shareLink(
                              context,
                              request: request,
                            );

                            Get.close(1);
                          } catch (e, s) {
                            Get.close(1);
                            log.e('Error sharing goal: $e', stackTrace: s);
                            ToastNotification.showSimpleNotification(
                              title: 'Failed to share goal. Please try again.',
                            );
                          }
                        },
                      ),
                    ],
                  ),

                  addVerticalSpacing(20),

                  Skeletonizer(
                    enabled: isLoadingUserInfo,
                    child: GestureDetector(
                      onTap: () {
                        Get.toNamed(
                          Routes.userDetailsScreen,
                          arguments: {
                            "userId": goal.userId ?? '',
                            "imageUrl": goal.profileImg ?? '',
                          },
                        );
                      },
                      child: Row(
                        children: [
                          /// Use nested `user` if available, else fallback to profile stats
                          ProfileImageBuilder(
                            radius: 25,
                            imageUrl:
                                profileState.profileStats?.data?.profileImg ??
                                    "",
                          ),
                          addHorizontalSpacing(AppSpacing.small),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                text: profileState.profileStats?.data?.name ??
                                    "Unknown",
                                color: context.blackColor,
                                weight: FontWeight.w500,
                                size: HelperFunctions.isTabletDevice(context)
                                    ? 10.sp
                                    : 14.sp,
                                fontFamily: "Lato",
                              ),
                              CustomText(
                                text: "Creator",
                                color: context.ashColor,
                                fontFamily: "Lato",
                                size: HelperFunctions.isTabletDevice(context)
                                    ? 10.sp
                                    : 14.sp,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  addVerticalSpacing(20),

                  // ▪️ GOAL TITLE
                  Text(
                    goal.title ?? "",
                    style: TextStyle(
                      fontSize: isTablet ? 18.sp : 22.sp,
                      fontFamily: "Lato",
                      fontWeight: FontWeight.w600,
                      color: context.textBlackColor,
                    ),
                  ),
                  addVerticalSpacing(6),

                  // ▪️ DESCRIPTION
                  Text(
                    goal.description ?? "",
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      height: 1.35,
                      fontFamily: "Lato",
                      color: context.ashColor,
                      fontWeight: FontWeight.w300,
                      fontSize: isTablet ? 12.sp : 14.sp,
                    ),
                  ),
                  addVerticalSpacing(20),

                  // ▪️ PARTICIPANTS + DATES
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _stackedParticipants(),
                          addHorizontalSpacing(5),
                          Text(
                            "+ Joined",
                            style: TextStyle(
                              fontSize: isTablet ? 10.sp : 12.sp,
                              color: ThemeColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 16.sp,
                            color: HexColor('#A786BE'),
                          ),
                          addHorizontalSpacing(6),
                          Text(
                            "${DateFormat('MMM dd, yyyy').format(goal.startDate!)} - "
                            "${DateFormat('MMM dd, yyyy').format(goal.endDate!)}",
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: HexColor('#A786BE'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  addVerticalSpacing(120),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // WIDGET HELPERS
  // ---------------------------------------------------------------------------

  Widget _circleButton({
    IconData? icon,
    Widget? child,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30.r),
      child: Container(
        height: 40.h,
        width: 40.h,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        child: Center(
          child: child ??
              Icon(
                icon,
                size: 20,
                color: Colors.black,
              ),
        ),
      ),
    );
  }

  Widget _stackedParticipants() {
    return SizedBox(
      width: 70.w,
      height: 35.h, // IMPORTANT fix
      child: Stack(
        clipBehavior: Clip.none,
        children: List.generate(
          3,
          (i) => Positioned(
            left: (i * 20.w),
            top: 0,
            child: CircleAvatar(
              radius: 14.r,
              backgroundImage: NetworkImage(
                HelperFunctions.getRandomImageUrl(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:intl/intl.dart';
// import 'package:swipe/config/theme/app_theme.dart';
// import 'package:swipe/core/utils/core_utils_exporter.dart';
// import 'package:swipe/core/utils/providers/context_contants.dart';
// import 'package:swipe/core/widget/core_widget_exporter.dart';
// import 'package:swipe/core/widget/rich_text/rich_text_exporter.dart';
// import 'package:swipe/core/widget/spacer.dart';
// import 'package:swipe/cores/others/local_storage.dart';
// import 'package:swipe/cores/others/logger_service.dart';
// import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
// import 'package:swipe/modules/goals/domain/model/goal_req_model.dart';
// import 'package:swipe/modules/goals/domain/model/single_goal_model.dart';
// import 'package:swipe/modules/goals/domain/view_model/goal_view_model.dart';
// import 'package:swipe/modules/goals/domain/view_model/goals_provider.dart';
// import 'package:swipe/modules/goals/presentation/widgets/top_right_menu.dart';

// class GoalDetailsView extends ConsumerStatefulWidget {
//   const GoalDetailsView({super.key});

//   @override
//   ConsumerState<GoalDetailsView> createState() => _GoalDetailsViewState();
// }

// class _GoalDetailsViewState extends ConsumerState<GoalDetailsView> {
//   String? goalId;

//   @override
//   void initState() {
//     super.initState();
//     _loadGoalFromArguments();

//     Future.microtask(() {
//       ref.read(globalBuildContextProvider.notifier).state = context;
//     });
//   }

//   void _loadGoalFromArguments() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final args = Get.arguments;

//       if (args != null && args is Map<String, dynamic>) {
//         goalId = args["goalId"];
//         if (goalId != null) {
//           log.d('Loading goal with ID: $goalId');

//           ref.read(goalsProvider.notifier).getSingleGoalDetails(goalId!);
//         }
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final goalState = ref.watch(goalsViewModelProvider);
//     final goalNotifier = ref.read(goalsViewModelProvider.notifier);
//     final state = ref.watch(goalsProvider);

//     final bool loading = state.isFetchGoalDetails || state.isLoading;

//     /// -------------- your new Goal model --------------
//     final SingleGoalModel? singleGoalModel = state.singleGoal;
//     final goal = singleGoalModel?.goal?.firstOrNull;
//     final appUserId = HiveStorage.userId;

//     final alreadyJoined =
//         (goalState.singleGoal?.goal ?? const <SingleGoalData>[])
//             .any((d) => d.userId == appUserId && d.id == goal!.id);

//     final isMe = appUserId == goal?.userId;

//     return Scaffold(
//       backgroundColor: context.backgroundColor,
//       appBar: AppBar(
//         backgroundColor: context.backgroundColor,
//         elevation: 0,
//         centerTitle: true,
//         title: Text(
//           "Goal Details",
//           style: TextStyle(
//             color: context.blackColor,
//             fontSize: 22,
//             fontWeight: FontWeight.bold,
//             fontFamily: "Lato",
//           ),
//         ),
//       ),
//       body: loading || goal == null
//           ? Center(
//               child: RotatingImageLoader(
//                 imagePath: AppImage.loader,
//                 size: 40,
//               ),
//             )
//           : Padding(
//               padding: EdgeInsets.symmetric(
//                 horizontal: Constants.pageHorizontalPadding,
//               ),
//               child: SingleChildScrollView(
//                 child: Column(
//                   children: [
//                     Container(
//                       width: double.infinity,
//                       padding: EdgeInsets.symmetric(
//                         vertical: AppSpacing.medium,
//                         horizontal: 17,
//                       ),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(
//                           width: 1,
//                           color: context.borderColor,
//                         ),
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           // ----------------- TITLE + MENU -----------------
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Flexible(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     CustomText(
//                                       text: goal.title ?? "",
//                                       size: 18,
//                                       weight: FontWeight.w600,
//                                       fontFamily: "Lato",
//                                       color: context.textBlackColor,
//                                     ),
//                                     CustomText(
//                                       text: goal.description ?? "",
//                                       size: 16,
//                                       fontFamily: "Lato",
//                                       color: context.ashColor,
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               Row(
//                                 children: [
//                                   if (goal.isReminderEnabled == true) ...[
//                                     IconBuilder(
//                                       iconPath: AppImage.alarmIcon,
//                                       size: 20,
//                                       color: ThemeColors.redColor,
//                                     ),
//                                     addHorizontalSpacing(AppSpacing.small),
//                                   ],
//                                   GoalBoxTopRightMenu(
//                                     singleGoalModel: singleGoalModel!,
//                                     isMe: appUserId == goal.userId,
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),

//                           addVerticalSpacing(AppSpacing.medium),

//                           // ----------------- DATES -----------------
//                           Row(
//                             children: [
//                               RichTextWidget(
//                                 texts: [
//                                   BaseText(
//                                     text: "Start Date: ",
//                                     style: TextStyle(
//                                       color: context.textGreyColor,
//                                       fontSize: 13,
//                                     ),
//                                   ),
//                                   if (goal.startDate != null)
//                                     BaseText(
//                                       text: DateFormat("dd MMM, y")
//                                           .format(goal.startDate!),
//                                       style: TextStyle(
//                                         color: context.blackColor,
//                                         fontFamily: "Lato",
//                                         fontSize: 13,
//                                         fontWeight: FontWeight.w600,
//                                       ),
//                                     ),
//                                 ],
//                               ),
//                               addHorizontalSpacing(AppSpacing.small),
//                               RichTextWidget(
//                                 texts: [
//                                   BaseText(
//                                     text: "End Date: ",
//                                     style: TextStyle(
//                                       color: context.textGreyColor,
//                                       fontSize: 13,
//                                     ),
//                                   ),
//                                   if (goal.endDate != null)
//                                     BaseText(
//                                       text: DateFormat("dd MMM, y")
//                                           .format(goal.endDate!),
//                                       style: TextStyle(
//                                         color: context.blackColor,
//                                         fontFamily: "Lato",
//                                         fontSize: 13,
//                                         fontWeight: FontWeight.w600,
//                                       ),
//                                     ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                           if (!isMe && !alreadyJoined)
//                             addVerticalSpacing(AppSpacing.medium),
//                           if (!isMe && !alreadyJoined)
//                             SwipeButton(
//                               width: 200,
//                               text: "Join Goal",
//                               loading: goalState.isJoining,
//                               onClick: () {
//                                 final newGoal = GoalRequestModel(
//                                   userId: HiveStorage.userId,
//                                   title: goal.title ?? '',
//                                   description: goal.description ?? '',
//                                   type: goal.type ?? '',
//                                   startDate: goal.startDate ?? DateTime.now(),
//                                   endDate: goal.endDate ??
//                                       DateTime.now()
//                                           .add(const Duration(days: 30)),
//                                   isReminderEnabled:
//                                       goal.isReminderEnabled ?? false,
//                                   reminderTime: goal.reminderTime ?? "09:00",
//                                   frequency: goal.frequency ?? 0,
//                                 );

//                                 goalNotifier.joinGoal(newGoal);
//                               },
//                             ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }
// }
