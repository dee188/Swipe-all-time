import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/hex_color.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';

class AudioCentricBoxBuilder extends ConsumerWidget {
  const AudioCentricBoxBuilder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: "Audio Prompt",
          color: context.textBlackColor,
          size: 16,
          weight: FontWeight.w500,
          fontFamily: "Lato",
        ),
        addVerticalSpacing(10),
        Container(
          height: 1.sh * .15,
          width: 1.sw,
          padding: EdgeInsets.symmetric(
            horizontal: 1.sw * .15,
            vertical: 10.h,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            color: context.isDarkMode
                ? context.primaryColor
                : context.secondaryColor.withValues(alpha: 0.37),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomText(
                text:
                    "Add a voice prompt to help your matches know how you sound. 😉 ",
                isCenter: true,
                size: 12.sp,
                weight: FontWeight.w400,
                color: context.ashColor,
                overflow: TextOverflow.clip,
              ),
              addVerticalSpacing(10),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 1.sw * .15,
                ),
                child: SwipeButton(
                  width: 100.w,
                  text: "Try it",
                  textColor: context.whiteColor,
                  color: HexColor('#BC97D6'),
                  onClick: () {
                    ref
                        .read(profileNotifierProvider.notifier)
                        .showAudioCentricBottomSheet();
                  },
                ),
              ),
            ],
          ),
        )
      ],
    );
  }
}
