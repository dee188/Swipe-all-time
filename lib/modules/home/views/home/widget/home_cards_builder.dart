// import 'dart:math' show pi;
//
// import 'package:carousel_slider_plus/carousel_slider_plus.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/core/utils/core_utils_exporter.dart';
// import 'package:swipe/modules/home/presentation/home_main/riverpod/local_provider.dart';
// import 'package:swipe/modules/home/presentation/home_main/widget/home_widget_exporter.dart';
//
// class HomeCardsBuilder extends ConsumerStatefulWidget {
//   const HomeCardsBuilder({
//     super.key,
//   });
//
//   @override
//   ConsumerState<HomeCardsBuilder> createState() => _HomeCardsBuilderState();
// }
//
// class _HomeCardsBuilderState extends ConsumerState<HomeCardsBuilder>
//     with SingleTickerProviderStateMixin {
//   ///
//   ///
//   ///
//   late AnimationController _animationController;
//   late Animation<Offset> _animation;
//   Offset _position = Offset.zero;
//   double _rotation = 0;
//   double _opacity = 1;
//   bool _isDragging = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: Duration(milliseconds: 300),
//     );
//
//     _animation = Tween<Offset>(
//       begin: Offset.zero,
//       end: Offset.zero,
//     ).animate(_animationController);
//
//     _animationController.addListener(() {
//       setState(() {
//         _position = _animation.value;
//       });
//     });
//   }
//
//   void _onPanUpdate(DragUpdateDetails details) {
//     setState(() {
//       _position += details.delta;
//       _rotation = _position.dx / 300; // Rotation effect
//       _opacity = (1 - _position.dx.abs() / 300).clamp(0.4, 1); // Opacity effect
//       _isDragging = true;
//     });
//   }
//
//   void _onPanEnd(DragEndDetails details) {
//     final double threshold = 150; // Minimum distance to trigger swipe
//     //
//     if (_position.dx > threshold) {
//       ref.read(localHomeProvider.notifier).updateCount();
//       HelperFunctions.showImagePopup(context, AppImage.like3dIcon);
//       //   _swipeAway(1); // Swipe right (like)
//     } else if (_position.dx < -threshold) {
//       ref.read(localHomeProvider.notifier).updateCount();
//       HelperFunctions.showImagePopup(context, AppImage.nopeIcon);
//       //   _swipeAway(-1); // Swipe left (dislike)
//     }
//     // else {
//     _resetPosition(); // Reset if not swiped far enough
//     // }
//   }
//
//   void _swipeAway(int direction) {
//     _animation = Tween<Offset>(
//       begin: _position,
//       end: Offset(direction * 500, 0), // Moves the card off-screen
//     ).animate(_animationController);
//
//     _animationController.forward().then((_) {
//       // if (images.isNotEmpty) {
//       setState(() {
//         // images.removeAt(0); // Remove the top card
//         _position = Offset.zero;
//         _rotation = 0;
//         _opacity = 1;
//         _isDragging = false;
//         _animationController.reset();
//       });
//       // }
//     });
//   }
//
//   void _resetPosition() {
//     _animation = Tween<Offset>(
//       begin: _position,
//       end: Offset.zero,
//     ).animate(_animationController);
//
//     _animationController.forward().then((_) {
//       setState(() {
//         _position = Offset.zero;
//         _rotation = 0;
//         _opacity = 1;
//         _isDragging = false;
//       });
//     });
//   }
//
//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }
//
//   ///
//   ///
//   ///
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onPanUpdate: _onPanUpdate,
//       onPanEnd: _onPanEnd,
//       child: AnimatedBuilder(
//         animation: _animationController,
//         builder: (context, child) {
//           return Transform.translate(
//             offset: _position,
//             child: Transform.rotate(
//               angle: _rotation * pi / 6,
//               child: Opacity(
//                 opacity: _opacity,
//                 child: HomeSliderCard().paddingSymmetric(horizontal: context.deviceWidth * .05),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//
//     ///
//     ///
//     ///
//     // CarouselSlider.builder(
//     //   itemCount: 15,
//     //   options: CarouselOptions(
//     //     height: context.isSmallDevice ? 430 : 501,
//     //     // aspectRatio: 16 / 9,
//     //     viewportFraction: 0.88,
//     //     initialPage: 0,
//     //     enableInfiniteScroll: false,
//     //     reverse: false,
//     //     autoPlayAnimationDuration: Duration(milliseconds: 800),
//     //     autoPlayCurve: Curves.easeInToLinear,
//     //     enlargeCenterPage: true,
//     //     enlargeFactor: 0.2,
//     //     onPageChanged: callbackFunction,
//     //     scrollDirection: Axis.horizontal,
//     //   ),
//     //   itemBuilder: (BuildContext context, int itemIndex, int pageViewIndex) {
//     //     return GestureDetector(
//     //       onPanUpdate: _onPanUpdate,
//     //       onPanEnd: _onPanEnd,
//     //       child: AnimatedBuilder(
//     //         animation: _animationController,
//     //         builder: (context, child) {
//     //           return Transform.translate(
//     //             offset: _position,
//     //             child: Transform.rotate(
//     //               angle: _rotation * pi / 6,
//     //               child: Opacity(
//     //                 opacity: _opacity,
//     //                 child: HomeSliderCard(),
//     //               ),
//     //             ),
//     //           );
//     //         },
//     //       ),
//     //     );
//     //
//     //     // ;
//     //   });
//   }
//
//   callbackFunction(int index, CarouselPageChangedReason reason) {}
// }
