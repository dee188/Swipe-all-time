import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';

class TakeSelfieView extends ConsumerWidget {
  const TakeSelfieView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: context.backgroundColor,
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
      bottomNavigationBar: Container(
        padding: EdgeInsets.only(
          left: Constants.pageHorizontalPadding,
          right: Constants.pageHorizontalPadding,
          bottom: AppSpacing.xLarge,
        ),
        child: SwipeButton(
          width: 200,
          text: "Take a selfie",
          onClick: () {
            // ref.read(verificationProvider.notifier).uploadSelfie(context);
            Get.toNamed(Routes.faceVerificationScreen);
          },
        ),
      ),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Image.asset(
            AppImage.selfie,
            height: 178,
            width: 178,
          ),
          addVerticalSpacing(AppSpacing.small),
          CustomText(
            text: "Take a selfie",
            size: 38,
            weight: FontWeight.w600,
            fontFamily: "Lato",
          ),
          addVerticalSpacing(AppSpacing.xSmall),
          CustomText(
            text: "We will compare this with your document.",
            size: 16,
            color: context.textGreyColor,
          ),
          addVerticalSpacing(AppSpacing.large),
          TakeSelfieItemBox(
            svgPath: AppImage.userIcon,
            label: "Face forward and make sure your face is captured clearly.",
          ),
          addVerticalSpacing(AppSpacing.large),
          TakeSelfieItemBox(
            svgPath: AppImage.glassBoyIcon,
            label:
                "Remove anything that covers your face. Eyeglasses  are okay.",
          ),
        ]),
      ),
    );
  }
}

class TakeSelfieItemBox extends StatelessWidget {
  final String svgPath, label;
  const TakeSelfieItemBox({
    super.key,
    required this.svgPath,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
          height: 36,
          width: 36,
          padding: EdgeInsets.all(4.5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              width: 1,
              color: context.borderColor,
            ),
            color: context.secondaryColor.withValues(alpha: 0.4),
          ),
          child: IconBuilder(iconPath: svgPath)),
      addHorizontalSpacing(AppSpacing.medium),
      Expanded(
        child: CustomText(
          text: label,
          color: context.textGreyColor,
        ),
      ),
    ]);
  }
}
