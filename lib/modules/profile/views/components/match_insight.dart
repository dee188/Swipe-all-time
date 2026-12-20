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
import 'package:swipe/modules/profile/model/chat_insight_model.dart';
import 'package:swipe/modules/profile/model/match_insight_model.dart';
import 'package:swipe/modules/profile/view_model/insight_view_model.dart';

class MatchedInsight extends HookConsumerWidget {
  const MatchedInsight({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(insightViewModelProvider);

    // Trigger fetch if data not loaded yet
    ref.listenManual(insightViewModelProvider, (_, next) {
      final vm = ref.read(insightViewModelProvider.notifier);
      if (next.chatStats == null) vm.fetchChatStats();
      if (next.matchStats == null) vm.fetchMatchStats();
    });

    final ChatInsightModel? chatStats = state.chatStats;
    final MatchInsightModel? matchStats = state.matchStats;

    final int withChatPercentage =
        chatStats?.data?.stats?.withChatPercentage ?? 0;
    final int noChatPercentage = chatStats?.data?.stats?.noChatPercentage ?? 0;
    final int totalMatches = chatStats?.data?.stats?.totalMatches ?? 0;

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
                      text: "$totalMatches",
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
                              "$withChatPercentage%",
                              "Chat",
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
                          percent: (withChatPercentage / 100).clamp(0, 1),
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
                              "$noChatPercentage%",
                              "Non-chatted",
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

              // Matches Grid
              Expanded(
                child: matchStats?.swipes?.isEmpty ?? true
                    ? Center(
                        child: CustomText(
                          text: "No matches yet",
                          size: 14.sp,
                          weight: FontWeight.w500,
                        ),
                      )
                    : GridView.builder(
                        padding: EdgeInsets.only(bottom: 20.h),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16.h,
                          crossAxisSpacing: 16.w,
                          childAspectRatio: 0.68,
                        ),
                        itemCount: matchStats!.swipes!.length,
                        itemBuilder: (context, index) => _matchCard(
                          context,
                          index,
                          matchStats.swipes![index],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legendDot(
      String percentage, String label, Color color, BuildContext context) {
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

  Widget _matchCard(BuildContext context, int index, dynamic swipeData) {
    final matchPercent = swipeData["matchPercent"] ?? 0;
    final name = swipeData["name"] ?? "Unknown";
    final age = swipeData["age"] ?? 0;
    final city = swipeData["city"] ?? "Unknown";
    final image = swipeData["profileImg"] ??
        "https://via.placeholder.com/150"; // fallback

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          width: 5.w,
          color: HexColor('#D1A8EE'),
        ),
        image: DecorationImage(
          image: NetworkImage(image),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          // Gradient overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    HexColor("#32174C").withValues(alpha: .8),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Match % badge
          Positioned(
            top: 0.h,
            left: 30.w,
            right: 30.w,
            child: Container(
              padding: EdgeInsets.only(bottom: 5.h),
              decoration: BoxDecoration(
                color: HexColor('#D1A8EE'),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20.r),
                  bottomRight: Radius.circular(20.r),
                ),
              ),
              child: CustomText(
                text: "$matchPercent% Match",
                size: 12.sp,
                isCenter: true,
                weight: FontWeight.w600,
                color: context.whiteColor,
              ),
            ),
          ),

          // Name + location
          Positioned(
            left: 10.w,
            bottom: 20.h,
            right: 10.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomText(
                      text: "$name, $age",
                      size: 18.sp,
                      weight: FontWeight.w700,
                      color: context.whiteColor,
                    ),
                    addHorizontalSpacing(6),
                    Container(
                      width: 8.w,
                      height: 8.w,
                      decoration: BoxDecoration(
                        color: HexColor('#13E398'),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                CustomText(
                  text: city,
                  size: 10.sp,
                  weight: FontWeight.w500,
                  color: context.whiteColor,
                ),
              ],
            ),
          ),
        ],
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

// class MatchedInsight extends StatefulHookConsumerWidget {
//   const MatchedInsight({super.key});

//   @override
//   ConsumerState<MatchedInsight> createState() => _MatchedInsightState();
// }

// class _MatchedInsightState extends ConsumerState<MatchedInsight> {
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
//                       crossAxisAlignment: CrossAxisAlignment
//                           .center, // ensures vertical alignment
//                       children: [
//                         // Left label
//                         Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           crossAxisAlignment: CrossAxisAlignment.end,
//                           children: [
//                             _legendDot(
//                               "15.6%",
//                               "Chat",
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
//                               "Non-chatted",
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

//               // Matches Grid
//               Expanded(
//                 child: GridView.builder(
//                   padding: EdgeInsets.only(bottom: 20.h),
//                   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                     crossAxisCount: 2,
//                     mainAxisSpacing: 16.h,
//                     crossAxisSpacing: 16.w,
//                     childAspectRatio: 0.68,
//                   ),
//                   itemCount: 10,
//                   itemBuilder: (context, index) => _matchCard(index),
//                 ),
//               ),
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

//   Widget _matchCard(int index) {
//     final matchPercent = [100, 94, 89, 80][index % 4];
//     final name = ["Jane", "Eddie", "Elena", "Suzan"][index % 4];
//     final age = 20;
//     final city = "HAMBURG";
//     final image = [
//       "https://randomuser.me/api/portraits/women/11.jpg",
//       "https://randomuser.me/api/portraits/women/12.jpg",
//       "https://randomuser.me/api/portraits/women/13.jpg",
//       "https://randomuser.me/api/portraits/women/14.jpg",
//     ][index % 4];

//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(20.r),
//         border: Border.all(
//           width: 5.w,
//           color: HexColor('#D1A8EE'),
//         ),
//         image: DecorationImage(
//           image: NetworkImage(image),
//           fit: BoxFit.cover,
//         ),
//       ),
//       child: Stack(
//         children: [
//           // Gradient overlay
//           Positioned.fill(
//             child: Container(
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(16.r),
//                 gradient: LinearGradient(
//                   begin: Alignment.bottomCenter,
//                   end: Alignment.topCenter,
//                   colors: [
//                     HexColor("#32174C").withValues(alpha: .8),
//                     Colors.transparent,
//                   ],
//                 ),
//               ),
//             ),
//           ),

//           // Match % badge
//           Positioned(
//             top: 0.h,
//             left: 30.w,
//             right: 30.w,
//             child: Container(
//               padding: EdgeInsets.only(
//                 bottom: 5.h,
//               ),
//               decoration: BoxDecoration(
//                 color: HexColor('#D1A8EE'),
//                 borderRadius: BorderRadius.only(
//                   bottomLeft: Radius.circular(20.r),
//                   bottomRight: Radius.circular(20.r),
//                 ),
//               ),
//               child: CustomText(
//                 text: "$matchPercent% Match",
//                 size: 12.sp,
//                 isCenter: true,
//                 weight: FontWeight.w600,
//                 color: context.whiteColor,
//               ),
//             ),
//           ),

//           // Name + location
//           Positioned(
//             left: 10.w,
//             bottom: 20.h,
//             right: 10.w,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     CustomText(
//                       text: "$name, $age",
//                       size: 18.sp,
//                       weight: FontWeight.w700,
//                       color: context.whiteColor,
//                     ),
//                     addHorizontalSpacing(6),
//                     Container(
//                       width: 8.w,
//                       height: 8.w,
//                       decoration: BoxDecoration(
//                         color: HexColor('#13E398'),
//                         shape: BoxShape.circle,
//                       ),
//                     ),
//                   ],
//                 ),
//                 CustomText(
//                   text: city,
//                   size: 10.sp,
//                   weight: FontWeight.w500,
//                   color: context.whiteColor,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
