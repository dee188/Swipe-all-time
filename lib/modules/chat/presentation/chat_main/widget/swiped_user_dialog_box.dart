import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/matches/view_model/match_view_model.dart';

class SwipedUserDialogBox extends StatefulHookConsumerWidget {
  const SwipedUserDialogBox({super.key});

  @override
  ConsumerState<SwipedUserDialogBox> createState() =>
      _SwipedUserDialogBoxState();
}

class _SwipedUserDialogBoxState extends ConsumerState<SwipedUserDialogBox>
    with SingleTickerProviderStateMixin {
  late final Duration frameDuration;
  late final AnimationController _controller;
  late final Animation<double> _leftIn;
  late final Animation<double> _rightIn;
  late final Animation<double> _scale;
  late final Animation<double> _leftTilt;
  late final Animation<double> _rightTilt;

  @override
  void initState() {
    super.initState();
    frameDuration = const Duration(milliseconds: 33);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    final slideCurve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.80, curve: Curves.easeInOutCubic),
    );
    final settleCurve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.70, 1.0, curve: Curves.elasticOut),
    );

    _leftIn = Tween<double>(begin: -1.2, end: 0).animate(slideCurve);
    _rightIn = Tween<double>(begin: 1.2, end: 0).animate(slideCurve);
    _scale = Tween<double>(begin: .94, end: 1.0).animate(settleCurve);

    _leftTilt = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: -16.0, end: -10.0), weight: 70),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: -12.0), weight: 30),
    ]).animate(_controller);

    _rightTilt = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 16.0, end: 10.0), weight: 70),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: 12.0), weight: 30),
    ]).animate(_controller);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.forward();
      matchInitializer();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void matchInitializer() {
    Future.wait([
      ref.read(matchesViewModelProvider.notifier).getMatches(),
    ]);
  }

  Widget _profilePolaroid({
    required String imageAsset,
    required double width,
    required double height,
    required double rotationDeg,
    required EdgeInsets padding,
    Color frameColor = const Color(0xFFF6C7DE),
  }) {
    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: frameColor,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .25),
            blurRadius: 18.r,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14.r),
        child: Transform.rotate(
          angle: rotationDeg * 3.1415926535 / 180,
          child: SwipeImageWidget(imageUrl: imageAsset),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = 1.sw;
    final h = 1.sh;
    final cardW = w * 0.44;
    final cardH = cardW * 1.25;
    final finalGap = 12.w;

    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Stack(
          fit: StackFit.expand,
          children: [
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: w,
                height: h,
                child: Image.asset(
                  AppImage.onboardingBg1,
                  height: context.deviceHeight,
                  width: context.deviceWidth,
                  filterQuality: FilterQuality.low,
                ),
              ),
            ),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final leftDx = _leftIn.value * (w * 0.55);
                final rightDx = _rightIn.value * (w * 0.55);
                final centerX = w / 2;
                final leftTargetX = centerX - cardW / 2 - finalGap / 2;
                final rightTargetX = centerX - cardW / 2 + finalGap / 2;
                final verticalAnchor = h * 0.30;

                return Transform.scale(
                  scale: _scale.value,
                  child: Stack(
                    children: [
                      Positioned(
                        top: verticalAnchor,
                        left: leftTargetX + leftDx,
                        child: Transform.rotate(
                          angle: (_leftTilt.value) * 3.1415926535 / 180,
                          child: _profilePolaroid(
                            imageAsset: HelperFunctions.getRandomImageUrl(),
                            width: cardW,
                            height: cardH,
                            rotationDeg: 0,
                            padding: EdgeInsets.all(12.r),
                            frameColor: const Color(0xFFF6C7DE),
                          ),
                        ),
                      ),
                      Positioned(
                        top: verticalAnchor + 70.h,
                        left: rightTargetX + rightDx,
                        child: Transform.rotate(
                          angle: (_rightTilt.value) * 3.1415926535 / 180,
                          child: _profilePolaroid(
                            imageAsset: HelperFunctions.getRandomImageUrl(),
                            width: cardW,
                            height: cardH,
                            rotationDeg: 0,
                            padding: EdgeInsets.all(12.r),
                            frameColor: const Color(0xFFD2E6F2),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: w,
                padding: EdgeInsets.only(
                  left: Constants.pageHorizontalPadding,
                  right: Constants.pageHorizontalPadding,
                  top: 28.h,
                  bottom: 32.h + MediaQuery.of(context).padding.bottom,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0C3F3).withValues(alpha: .55),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(28.r),
                    topRight: Radius.circular(28.r),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomText(
                      text: "You Connected\nWith Racheal",
                      size: 26.sp,
                      isCenter: true,
                      letterSpacing: -0.2,
                      letterHeight: 1.25.h,
                      color: Colors.white,
                      weight: FontWeight.w700,
                    ),
                    addVerticalSpacing(8.h),
                    CustomText(
                      text: "Your feelings are mutual — it’s nice to say hi!",
                      size: 12.sp,
                      isCenter: true,
                      color: Colors.white.withValues(alpha: .9),
                      weight: FontWeight.w400,
                    ),
                    addVerticalSpacing(20.h),
                    SwipeButton(
                      width: 1.sw,
                      text: "Chat",
                      color: context.primaryColor,
                      textColor: context.whiteColor,
                      onClick: () {
                        Get.toNamed(Routes.onboardingAuthMethodScreen);
                      },
                    ),
                    addVerticalSpacing(10.h),
                    CustomTextButton(
                      text: "Chat Later",
                      textSize: 14.sp,
                      weight: FontWeight.w600,
                      color: context.whiteColor,
                      onClick: () => Get.toNamed(Routes.loginMainScreen),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 52.h,
              left: 0,
              right: 0,
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: Constants.pageHorizontalPadding),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(width: 28.w),
                    CustomText(
                      text: "Onboarding",
                      size: 14.sp,
                      color: Colors.white70,
                      weight: FontWeight.w600,
                    ),
                    SizedBox(width: 28.w),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
