// import 'package:flutter/material.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/config/theme/app_theme.dart';
// import 'package:swipe/core/image_handler/swipe_image_render.dart';
// import 'package:swipe/core/utils/core_utils_exporter.dart';
// import 'package:swipe/modules/home/data/data_source/dummy_users.dart';
// import 'package:swipe/modules/home/presentation/home_main/riverpod/local_provider.dart';
// import 'package:swipe/modules/home/presentation/home_main/widget/home_widget_exporter.dart';

// class HomeSliderCard extends ConsumerWidget {
//   const HomeSliderCard({
//     super.key,
//   });
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final localState = ref.watch(localHomeProvider);
//     // final userInfo = dummyUsers[localState.currentCardIndex];
//     return Stack(children: [
//       Container(
//         width: context.deviceWidth,
//         height: context.isSmallDevice ? 430 : 501,
//         decoration: BoxDecoration(
//             color: context.whiteColor,
//             borderRadius: BorderRadius.circular(
//               35.25,
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: HexColor("#3B4056").withValues(alpha: 0.2),
//                 offset: Offset(0, 20.75),
//                 blurRadius: 41.47,
//                 spreadRadius: 0,
//               ),
//             ]),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(
//             35.25,
//           ),
//           child: SwipeImageWidget(
//             imageUrl: userInfo["profilePicture"],
//             fit: BoxFit.cover,
//           ),
//         ),
//       ),
//       HomeSliderInfoBox(
//         userName: userInfo["name"] ?? "",
//         userAddress: userInfo["address"] ?? "",
//       ),
//       HomeSliderEventBox(),
//     ]);
//   }
// }
