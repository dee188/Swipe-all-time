import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/rich_text/rich_text_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/home/data/model/home_feed_model.dart';

class HomeFeedUserEssentialBox extends ConsumerWidget {
  final HomeFeedProfileInfo matchInfo;
  const HomeFeedUserEssentialBox({
    super.key,
    required this.matchInfo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: "Essentials ",
          color: context.textBlackColor,
          weight: FontWeight.w600,
          fontFamily: "Lato",
          size: HelperFunctions.isTabletDevice(context) ? 12.sp : 18.sp,
        ),
        addVerticalSpacing(AppSpacing.small),
        Container(
          alignment: Alignment.center,
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 15,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: context.whiteColor.withValues(alpha: .7),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 45,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  shrinkWrap: true,
                  children: [
                    IconInfoRow(
                      label: "${matchInfo.metadata?.age}",
                      svgPath: AppImage.newBirthdayIcon,
                    ),
                    Seperator(),
                    IconInfoRow(
                      label: "${matchInfo.metadata?.gender}",
                      svgPath: AppImage.newGenderIcon,
                    ),
                    Seperator(),
                    IconInfoRow(
                      label: HelperFunctions.convertCmToHeight(
                        matchInfo.metadata?.height ?? 0,
                      ),
                      svgPath: AppImage.newMeterIcon,
                    ),
                    Seperator(),
                    IconInfoRow(
                      label: "${matchInfo.metadata?.smoking}",
                      svgPath: AppImage.newSmokeIcon,
                    ),
                    Seperator(),
                    IconInfoRow(
                      label: "${matchInfo.metadata?.drinking}",
                      svgPath: AppImage.newDrinkIcon,
                    ),
                    Seperator(),
                    IconInfoRow(
                      label: matchInfo.metadata?.pauseProfile == 'false'
                          ? "Not Active"
                          : "Active",
                      svgPath: AppImage.notActiveIcon,
                    ),
                  ],
                ),
              ),
              CustomDivider(),
              addVerticalSpacing(AppSpacing.large),
              RichTextWidget(
                texts: [
                  BaseText(
                    text: "I’m interested in\n",
                    style: GoogleFonts.lato(
                      color: context.textGreyColor,
                      fontSize: HelperFunctions.isTabletDevice(context)
                          ? 12.sp
                          : 14.sp,
                    ),
                  ),
                  BaseText(
                    text: "${matchInfo.metadata?.education}",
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
              addVerticalSpacing(
                AppSpacing.small,
              ),
              CustomDivider(),
              addVerticalSpacing(AppSpacing.large),
              IconInfoRow(
                label: "${matchInfo.metadata?.religion} ",
                svgPath: AppImage.prayIcon,
              ),
              addVerticalSpacing(AppSpacing.small),
              if (matchInfo.metadata?.occupation != null) ...[
                CustomDivider(),
                addVerticalSpacing(AppSpacing.large),
                IconInfoRow(
                  label: "${matchInfo.metadata?.occupation}",
                  svgPath: AppImage.jobIcon,
                ),
                addVerticalSpacing(AppSpacing.small),
              ],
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
        Container(
          height: 20.h,
          color: context.borderColor,
          width: 1.w,
        ),
        addHorizontalSpacing(AppSpacing.medium),
      ],
    );
  }
}

class IconInfoRow extends StatelessWidget {
  final String label, svgPath;
  const IconInfoRow({
    super.key,
    required this.label,
    required this.svgPath,
  });

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      SvgPicture.asset(
        svgPath,
        colorFilter: context.isDarkMode
            ? ColorFilter.mode(Colors.white, BlendMode.srcIn)
            : null,
      ),
      addHorizontalSpacing(AppSpacing.xSmall),
      CustomText(
        text: label,
        size: HelperFunctions.isTabletDevice(context)
            ? 10
            : context.isSmallDevice
                ? 14
                : 16,
        fontFamily: "Lato",
      ),
    ]);
  }
}
