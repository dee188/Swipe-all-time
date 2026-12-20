import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/assets_managment.dart';
import 'package:swipe/core/utils/hex_color.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/model/basic_info_model.dart';
import 'package:swipe/modules/profile/view_model/insight_view_model.dart';

class ReachInsight extends HookConsumerWidget {
  const ReachInsight({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(insightViewModelProvider);

    // Trigger fetch if not loaded yet
    ref.listenManual(insightViewModelProvider, (_, next) {
      final vm = ref.read(insightViewModelProvider.notifier);
      if (next.profileStats == null) vm.fetchProfileStats();
    });

    final BasicInfoModel? profileStats = state.profileStats;

    final int totalReaches = profileStats?.data?.stats?.reaches ?? 0;
    final int totalMatches = profileStats?.data?.stats?.matches ?? 0;

    final double matchedPercentage =
        totalReaches > 0 ? (totalMatches / totalReaches) * 100 : 0;
    final double nonMatchedPercentage = 100 - matchedPercentage.clamp(0, 100);

    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            children: [
              addVerticalSpacing(16),

              // Back + Title
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: SizedBox(
                      height: 40.h,
                      width: 40.w,
                      child: Center(
                        child: SvgPicture.asset(AppImage.mainBackIcon),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: CustomText(
                        text: "Insights",
                        size: 18.sp,
                        weight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(width: 48.w),
                ],
              ),

              addVerticalSpacing(8),

              // Donut Chart + Label
              Center(
                child: Column(
                  children: [
                    CustomText(
                      text: "$totalReaches",
                      size: 28.sp,
                      weight: FontWeight.bold,
                    ),
                    addVerticalSpacing(20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Left label
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _legendDot(
                              "${matchedPercentage.toStringAsFixed(1)}%",
                              "Matched",
                              HexColor("#3D0B5E"),
                              context,
                            ),
                            Container(height: 80.h),
                          ],
                        ),

                        addHorizontalSpacing(20),

                        // Donut chart
                        CircularPercentIndicator(
                          animation: true,
                          animationDuration: 1000,
                          radius: 80.r,
                          lineWidth: 20.w,
                          percent: (matchedPercentage / 100).clamp(0.0, 1.0),
                          startAngle: 280,
                          backgroundWidth: -1,
                          progressBorderColor: context.whiteColor,
                          circularStrokeCap: CircularStrokeCap.square,
                          backgroundColor: HexColor("#E9D5FA"),
                          progressColor: HexColor("#3D0B5E"),
                          center: const SizedBox.shrink(),
                        ),
                        addHorizontalSpacing(20),

                        // Right label
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(height: 80.h),
                            _legendDot(
                              "${nonMatchedPercentage.toStringAsFixed(1)}%",
                              "Non-matched",
                              HexColor("#D4B7F1"),
                              context,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              addVerticalSpacing(30.h),

              // User List (demo: just show name + username from profileStats)
              Expanded(
                child: profileStats?.data == null
                    ? Center(
                        child: CustomText(
                          text: "No reach data available",
                          size: 14.sp,
                          weight: FontWeight.w500,
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        itemCount: 1, // Currently only single user info
                        itemBuilder: (_, index) => _userCard(
                          context,
                          profileStats!.data!,
                          matchedPercentage >= 50,
                        ),
                      ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _legendDot(
    String percentage,
    String label,
    Color color,
    BuildContext context,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: percentage,
          size: 20.sp,
          weight: FontWeight.w700,
          color: context.blackColor,
        ),
        Row(
          children: [
            Container(
              width: 8.w,
              height: 8.w,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            addHorizontalSpacing(6),
            CustomText(
              text: label,
              size: 14.sp,
              weight: FontWeight.w600,
              color: context.ashColor,
            ),
          ],
        ),
      ],
    );
  }

  Widget _userCard(BuildContext context, BasicInfoData user, bool matched) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 6.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 15.h),
      decoration: BoxDecoration(
        color: context.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            decoration: BoxDecoration(
              border: Border.all(width: 3.w, color: HexColor('#DD88CF')),
              shape: BoxShape.circle,
            ),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(width: 2.w, color: context.whiteColor),
                shape: BoxShape.circle,
              ),
              child: CircleAvatar(
                radius: 22.r,
                backgroundImage: NetworkImage(
                  user.profileImg ??
                      "https://via.placeholder.com/150", // fallback
                ),
              ),
            ),
          ),
          addHorizontalSpacing(12),

          // Name & Username
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: user.name ?? "Unknown",
                  size: 16.sp,
                  weight: FontWeight.w500,
                  color: context.blackColor,
                ),
                CustomText(
                  text: "@${user.username ?? "user"}",
                  size: 12.sp,
                  weight: FontWeight.w400,
                  color: context.ashColor,
                ),
              ],
            ),
          ),

          // Action buttons
          if (!matched) ...[
            _circleIcon(
              context,
              AppImage.cancelIcon,
              HexColor("#ECE2F3"),
            ),
            addHorizontalSpacing(8),
            _circleIcon(
              context,
              AppImage.heartIcon,
              HexColor("#ECE2F3"),
              iconColor: HexColor("#32174C"),
            ),
          ] else
            _circleIcon(
              context,
              AppImage.messageMultiple,
              HexColor("#32174C"),
              iconColor: Colors.white,
            ),
        ],
      ),
    );
  }

  Widget _circleIcon(
    BuildContext context,
    String icon,
    Color bg, {
    Color? iconColor,
  }) {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bg,
        boxShadow: [
          BoxShadow(
            color: context.blackColor.withValues(alpha: .08),
            blurRadius: 8.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SvgPicture.asset(
        icon,
        height: 16.sp,
        colorFilter: ColorFilter.mode(
          iconColor ?? HexColor('#32174C'),
          BlendMode.srcIn,
        ),
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:get/get.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:percent_indicator/circular_percent_indicator.dart';
// import 'package:swipe/config/theme/app_theme.dart';
// import 'package:swipe/core/utils/assets_managment.dart';
// import 'package:swipe/core/utils/hex_color.dart';
// import 'package:swipe/core/widget/custom_text.dart';
// import 'package:swipe/core/widget/spacer.dart';

// class ReachInsight extends StatefulHookConsumerWidget {
//   const ReachInsight({super.key});

//   @override
//   ConsumerState<ReachInsight> createState() => _ReachInsightState();
// }

// class _ReachInsightState extends ConsumerState<ReachInsight> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: context.backgroundColor,
//       body: SafeArea(
//         bottom: false,
//         child: Padding(
//           padding: EdgeInsets.symmetric(horizontal: 20.w),
//           child: Column(
//             children: [
//               addVerticalSpacing(16),

//               // Back + Title
//               Row(
//                 children: [
//                   GestureDetector(
//                     onTap: () => Get.back(),
//                     child: SizedBox(
//                       height: 40.h,
//                       width: 40.w,
//                       child: Center(
//                         child: SvgPicture.asset(
//                           AppImage.mainBackIcon,
//                         ),
//                       ),
//                     ),
//                   ),
//                   Expanded(
//                     child: Center(
//                       child: CustomText(
//                         text: "Insights",
//                         size: 18.sp,
//                         weight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                   SizedBox(width: 48.w),
//                 ],
//               ),

//               addVerticalSpacing(8),

//               // Donut Chart + Label
//               Center(
//                 child: Column(
//                   children: [
//                     CustomText(
//                       text: "278K",
//                       size: 28.sp,
//                       weight: FontWeight.bold,
//                     ),
//                     addVerticalSpacing(20),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       children: [
//                         // Left label
//                         Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           crossAxisAlignment: CrossAxisAlignment.end,
//                           children: [
//                             _legendDot(
//                               "15.6%",
//                               "Matched",
//                               HexColor("#3D0B5E"),
//                             ),
//                             Container(height: 80.h),
//                           ],
//                         ),

//                         addHorizontalSpacing(20),

//                         // Donut chart
//                         CircularPercentIndicator(
//                           animation: true,
//                           animationDuration: 1000,
//                           radius: 80.r,
//                           lineWidth: 20.w,
//                           percent: 0.20,
//                           startAngle: 280,
//                           backgroundWidth: -1,
//                           progressBorderColor: context.whiteColor,
//                           circularStrokeCap: CircularStrokeCap.square,
//                           backgroundColor: HexColor("#E9D5FA"),
//                           progressColor: HexColor("#3D0B5E"),
//                           center: const SizedBox.shrink(),
//                         ),
//                         addHorizontalSpacing(20),

//                         // Right label
//                         Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Container(height: 80.h),
//                             _legendDot(
//                               "84.4%",
//                               "Non-matched",
//                               HexColor("#D4B7F1"),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),

//               addVerticalSpacing(30.h),

//               // User List
//               Expanded(
//                 child: ListView.builder(
//                   padding: EdgeInsets.symmetric(horizontal: 16.w),
//                   itemCount: 10,
//                   itemBuilder: (_, index) => _userCard(context, index),
//                 ),
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _legendDot(String percentage, String label, Color color) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         CustomText(
//           text: percentage,
//           size: 20.sp,
//           weight: FontWeight.w700,
//           color: context.blackColor,
//         ),
//         Row(
//           children: [
//             Container(
//               width: 8.w,
//               height: 8.w,
//               decoration: BoxDecoration(
//                 color: color,
//                 shape: BoxShape.circle,
//               ),
//             ),
//             addHorizontalSpacing(6),
//             CustomText(
//               text: label,
//               size: 14.sp,
//               weight: FontWeight.w600,
//               color: context.ashColor,
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _userCard(BuildContext context, int index) {
//     final bool matched = index % 3 == 0;

//     return Container(
//       margin: EdgeInsets.symmetric(vertical: 6.h),
//       padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 15.h),
//       decoration: BoxDecoration(
//         color: context.whiteColor,
//         borderRadius: BorderRadius.circular(12.r),
//       ),
//       child: Row(
//         children: [
//           // Avatar
//           Container(
//             decoration: BoxDecoration(
//               border: Border.all(
//                 width: 3.w,
//                 color: HexColor('#DD88CF'),
//               ),
//               shape: BoxShape.circle,
//             ),
//             child: Container(
//               decoration: BoxDecoration(
//                 border: Border.all(
//                   width: 2.w,
//                   color: context.whiteColor,
//                 ),
//                 shape: BoxShape.circle,
//               ),
//               child: CircleAvatar(
//                 radius: 22.r,
//                 backgroundImage: const NetworkImage(
//                   "https://randomuser.me/api/portraits/women/44.jpg",
//                 ),
//               ),
//             ),
//           ),
//           addHorizontalSpacing(12),

//           // Name & Username
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 CustomText(
//                   text: "Floyd Miles",
//                   size: 16.sp,
//                   weight: FontWeight.w500,
//                   color: context.blackColor,
//                 ),
//                 CustomText(
//                   text: "@floydmiles",
//                   size: 12.sp,
//                   weight: FontWeight.w400,
//                   color: context.ashColor,
//                 ),
//               ],
//             ),
//           ),

//           // Action buttons
//           if (!matched) ...[
//             _circleIcon(
//               AppImage.cancelIcon,
//               HexColor("#ECE2F3"),
//             ),
//             addHorizontalSpacing(8),
//             _circleIcon(
//               AppImage.heartIcon,
//               HexColor("#ECE2F3"),
//               iconColor: HexColor("#32174C"),
//             ),
//           ] else
//             _circleIcon(
//               AppImage.messageMultiple,
//               HexColor("#32174C"),
//               iconColor: Colors.white,
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _circleIcon(
//     String icon,
//     Color bg, {
//     Color? iconColor,
//   }) {
//     return Container(
//       padding: EdgeInsets.all(10.w),
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         color: bg,
//         boxShadow: [
//           BoxShadow(
//             color: context.blackColor.withValues(alpha: .08),
//             blurRadius: 8.r,
//             offset: Offset(0, 4),
//           ),
//         ],
//       ),
//       child: SvgPicture.asset(
//         icon,
//         height: 16.sp,
//         colorFilter: ColorFilter.mode(
//           iconColor ?? HexColor('#32174C'),
//           BlendMode.srcIn,
//         ),
//       ),
//     );
//   }
// }
