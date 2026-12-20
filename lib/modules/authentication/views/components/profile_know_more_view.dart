import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/local_data/local_data_exporter.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/rich_text/rich_text_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../domain/view_model/notifier/profile_provider.dart';
import '../widgets/auth_profile_widget_exporter.dart';

class ProfileKnowMoreView extends HookConsumerWidget {
  const ProfileKnowMoreView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () {
            Get.back();
          },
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
        actions: [
          CustomText(
            text: '7 / 7',
            fontFamily: "Lato",
            letterHeight: 1.1,
            weight: FontWeight.w500,
            letterSpacing: -1,
            size: 20.sp,
            color: context.textGreyColor,
          ).paddingOnly(
            right: Constants.pageHorizontalPadding,
          ),
        ],
      ),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            addVerticalSpacing(10),
            CustomText(
              text: "Let’s get to know you better",
              fontFamily: "Lato",
              letterHeight: 1.1,
              weight: FontWeight.w700,
              letterSpacing: -1,
              size: HelperFunctions.isTabletDevice(context)
                  ? 22.sp
                  : HelperFunctions.getItemSize(38, 13),
            ),
            addVerticalSpacing(10),
            SizedBox(
              width: 345.w,
              child: RichTextWidget(
                texts: [
                  BaseText(
                    text:
                        "Fill at least two prompts in each section below. The Bio section is ",
                    style: GoogleFonts.lato(
                      color: context.ashColor,
                      fontSize: HelperFunctions.isTabletDevice(context)
                          ? 12.sp
                          : 14.sp,
                    ),
                  ),
                  BaseText(
                    text: "compulsory.",
                    style: GoogleFonts.lato(
                      color: HexColor("#6d53f4"),
                      fontWeight: FontWeight.w700,
                      fontSize: HelperFunctions.isTabletDevice(context)
                          ? 12.sp
                          : 14.sp,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    addVerticalSpacing(30),
                    BioBuilderBox(
                      description: "",
                    ),
                    addVerticalSpacing(20),
                    ProfileKnowMoreOthersBox(
                      description:
                          'You are required to answer at least one prompt in each section.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwipeButton(
            width: 200,
            text: "Save & Submit",
            textColor: context.buttonTextColor,
            textFontWeight: FontWeight.w600,
            onClick: () {
              ref
                  .read(profileNotifierProvider.notifier)
                  .completeProfileUpdate();
              LocalDataHandler.storeData(
                itemKey: LocalDataString.stillOnboarding,
                data: false,
              );
            },
          ).paddingSymmetric(horizontal: 20.w),
          addVerticalSpacing(20)
        ],
      ),
    );
  }
}
