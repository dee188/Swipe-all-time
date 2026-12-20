import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/rich_text/rich_text_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/model/profile/preference_model_res.dart';
import 'package:swipe/model/profile/user_profile_res.dart';
import 'package:swipe/modules/home/views/home/widget/home_widget_exporter.dart';

class UserEssentialBox extends ConsumerWidget {
  final ProfileData profileInfo;
  final PreferenceData? preferenceInfo;
  const UserEssentialBox({
    super.key,
    required this.preferenceInfo,
    required this.profileInfo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Prefer values from ProfileData; fall back to PreferenceData when sensible
    final smoking = profileInfo.smoking ?? preferenceInfo?.smokingPreference;
    final drinking = profileInfo.drinking ?? preferenceInfo?.drinkingPreference;

    final relationshipText = profileInfo.relationshipIntention ??
        (preferenceInfo?.relationshipIntentPreference?.join(", ") ?? "");

    final religion = profileInfo.religion ??
        ((preferenceInfo?.religionPreference?.isNotEmpty ?? false)
            ? preferenceInfo!.religionPreference!.join(", ")
            : null);

//  final occupation = profileInfo.occupation ??
//         ((preferenceInfo?.occupation?.isNotEmpty ?? false)
//             ? preferenceInfo!.occupation!.join(", ")
//             : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: "Essentials",
          color: context.textBlackColor,
          weight: FontWeight.w600,
          fontFamily: "Lato",
          size: HelperFunctions.isTabletDevice(context) ? 12 : 18,
        ),
        addVerticalSpacing(AppSpacing.small),
        Container(
          alignment: Alignment.center,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: context.whiteColor.withValues(alpha: .7),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if ((smoking != null && smoking.isNotEmpty) ||
                  (drinking != null && drinking.isNotEmpty)) ...[
                SizedBox(
                  height: 45,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    shrinkWrap: true,
                    children: [
                      if (smoking != null && smoking.isNotEmpty) ...[
                        IconInfoRow(
                            label: smoking, svgPath: AppImage.smokeIcon),
                        const Seperator(),
                      ],
                      if (drinking != null && drinking.isNotEmpty) ...[
                        IconInfoRow(
                            label: drinking, svgPath: AppImage.drinkIcon),
                      ],
                    ],
                  ),
                ),
                const CustomDivider(),
                addVerticalSpacing(AppSpacing.medium),
              ],
              if (relationshipText.isNotEmpty) ...[
                RichTextWidget(
                  texts: [
                    BaseText(
                      text: "I’m interested in\n",
                      style: GoogleFonts.lato(
                        color: context.textGreyColor,
                        fontSize: HelperFunctions.isTabletDevice(context)
                            ? 13.sp
                            : 14,
                      ),
                    ),
                    BaseText(
                      text: relationshipText,
                      style: GoogleFonts.lato(
                        color: context.blackColor,
                        fontSize: HelperFunctions.isTabletDevice(context)
                            ? 12.sp
                            : 16.sp,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
                addVerticalSpacing(AppSpacing.small),
                const CustomDivider(),
                addVerticalSpacing(AppSpacing.medium),
              ],

              if (religion != null && religion.isNotEmpty) ...[
                IconInfoRow(label: religion, svgPath: AppImage.prayIcon),
                addVerticalSpacing(AppSpacing.small),
              ],

              // if (occupation != null && occupation.isNotEmpty) ...[
              //   IconInfoRow(label: occupation, svgPath: AppImage.jobIcon),
              //   addVerticalSpacing(AppSpacing.small),
              // ],

              // Occupation removed (not in ProfileData)
            ],
          ),
        ),
      ],
    );
  }
}

class Seperator extends StatelessWidget {
  const Seperator({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        addHorizontalSpacing(AppSpacing.medium),
        Container(height: 20, color: context.borderColor, width: 1),
        addHorizontalSpacing(AppSpacing.medium),
      ],
    );
  }
}
