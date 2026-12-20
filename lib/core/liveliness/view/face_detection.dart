import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/liveliness/riverpod/liveliness_provider.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'face_detection/face_detector.dart' show FaceDetectorView;
import 'rule_set/rule_set.dart' show Rulesets;

class FaceDetector extends ConsumerWidget {
  const FaceDetector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const _FaceDetector();
  }
}

class _FaceDetector extends ConsumerStatefulWidget {
  const _FaceDetector();

  @override
  ConsumerState<_FaceDetector> createState() => __FaceDetectorState();
}

class __FaceDetectorState extends ConsumerState<_FaceDetector> {
  final List<Rulesets> _completedRuleset = [];
  final TextStyle _textStyle = const TextStyle();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: SizedBox(
            height: 24.h,
            width: 24.w,
            child: Center(
              child: SvgPicture.asset(
                AppImage.backIcon,
                colorFilter: ColorFilter.mode(
                  context.primaryColor,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
      ),
      body: FaceDetectorView(
        cameraSize: Size(320.sp, 320.sp),
        onSuccessValidation: (validated) {
          log.d('Face verification is completed, Validation');
        },
        onValidationDone: (controller) {
          Future.microtask(() {
            Get.offNamed(
              Routes.faceVerificationPreviewScreen,
            );
          });
        },
        child: ({required countdown, required state, required hasFace}) =>
            Column(
          children: [
            addVerticalSpacing(AppSpacing.medium),
            Row(
              spacing: 10,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 150),
                    child: Text(
                      hasFace ? 'User face found' : 'User face not found',
                      style: _textStyle.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.w400,
                          fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Text(getHintText(state),
                style: _textStyle.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                    fontSize: 20)),
            if (countdown > 0)
              Text.rich(
                textAlign: TextAlign.center,
                TextSpan(children: [
                  const TextSpan(text: 'IN'),
                  const TextSpan(text: '\n'),
                  TextSpan(
                      text: countdown.toString(),
                      style: _textStyle.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                          fontSize: 22))
                ]),
                style: _textStyle.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              )
            else ...[
              const SizedBox(height: 50),
              const CupertinoActivityIndicator()
            ]
          ],
        ),
        onRulesetCompleted: (ruleset) {
          if (!_completedRuleset.contains(ruleset)) {
            _completedRuleset.add(ruleset);
            Future.microtask(
              () async {
                await Future.delayed(const Duration(milliseconds: 900));
                ref.read(captureProvider.notifier).capturePhoto();
              },
            );
          }
        },
      ),
    );
  }
}

String getHintText(Rulesets state) {
  String hint_ = '';
  switch (state) {
    case Rulesets.smiling:
      hint_ = 'Please Smile';
      break;
    case Rulesets.blink:
      hint_ = 'Please Blink';
      break;
    case Rulesets.tiltUp:
      hint_ = 'Please Look Up';
      break;
    case Rulesets.tiltDown:
      hint_ = 'Please Look Down';
      break;
    case Rulesets.toLeft:
      hint_ = 'Please Look Left';
      break;
    case Rulesets.toRight:
      hint_ = 'Please Look Right';
      break;
  }
  return hint_;
}
