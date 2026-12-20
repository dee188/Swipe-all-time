import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/assets_managment.dart';
import 'package:swipe/core/utils/hex_color.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/spacer.dart';

class AccountPremiumSectionBox extends StatefulWidget {
  const AccountPremiumSectionBox({super.key});

  @override
  State<AccountPremiumSectionBox> createState() =>
      _AccountPremiumSectionBoxState();
}

class _AccountPremiumSectionBoxState extends State<AccountPremiumSectionBox> {
  int _activePage = 0;
  final PageController _pageController = PageController(viewportFraction: 0.75);

  void _onPageChanged(int index) {
    setState(() {
      _activePage = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        addVerticalSpacing(16),

        // PageView for cards
        SizedBox(
          height: 160.h,
          child: PageView(
            padEnds: false,
            controller: _pageController,
            onPageChanged: _onPageChanged,
            children: [
              _buildPlanCard(
                context,
                title: "Premium",
                subtitle:
                    "Unlock all our features to be in total control of your experience.",
                buttonText: "Go premium",
                onPressed: () {
                  Get.toNamed(Routes.premiumPlanScreen);
                },
              ),
              _buildPlanCard(
                context,
                title: "Boost",
                subtitle:
                    "More chances to match with extra features to boost your profile.",
                buttonText: "Boost profile",
                onPressed: () {
                  Get.toNamed(Routes.boostProfileMainScreen);
                },
              ),
            ],
          ),
        ),

        addVerticalSpacing(24),

        // Features Table Header
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: CustomText(
                  text: "What you get:",
                  size: 14.sp,
                  weight: FontWeight.w700,
                  color: context.blackColor,
                ),
              ),
              Spacer(),
              Expanded(
                child: CustomText(
                  text: "Premium",
                  size: 14.sp,
                  weight: FontWeight.w700,
                  color: (_activePage == 0
                      ? context.blackColor
                      : HexColor('#F1E4FA')),
                ),
              ),
              Spacer(),
              Expanded(
                child: CustomText(
                  text: "Boost",
                  size: 14.sp,
                  weight: FontWeight.w700,
                  color: (_activePage == 1
                      ? context.blackColor
                      : HexColor('#F1E4FA')),
                ),
              ),
            ],
          ),
        ),

        addVerticalSpacing(12),

        // Feature Rows
        _buildFeatureRow("Advanced Filters", premium: true, boost: true),
        _buildFeatureRow("Unlimited Likes", premium: true, boost: false),
        _buildFeatureRow("3 Spotlight a week", premium: true, boost: true),
        _buildFeatureRow("Unlimited Unwind", premium: true, boost: false),
      ],
    );
  }

  Widget _buildPlanCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String buttonText,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: EdgeInsets.only(left: 20.w, right: 10.w),
      child: Container(
        width: 1.sw * .7,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: HexColor('#EEDFF9'),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CustomText(
              text: title,
              size: 16.sp,
              weight: FontWeight.w700,
            ),
            addVerticalSpacing(8),
            CustomText(
              text: subtitle,
              size: 12.sp,
              isCenter: true,
              maxLines: 3,
              weight: FontWeight.w400,
              color: HexColor('#32174C'),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: context.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.r),
                ),
              ),
              child: CustomText(
                text: buttonText,
                color: Colors.white,
                size: 12.sp,
                weight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureRow(
    String feature, {
    required bool premium,
    required bool boost,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                CustomText(
                  text: feature,
                  size: 12.sp,
                  weight: FontWeight.w400,
                ),
                SizedBox(width: 5.w),
                SvgPicture.asset(AppImage.infoCircle, width: 14.w),
              ],
            ),
          ),

          // Premium Column
          Expanded(
            child: Icon(
              Icons.check,
              size: 18.sp,
              color: premium
                  ? (_activePage == 0
                      ? HexColor('#AF52DE')
                      : HexColor('#F1E4FA'))
                  : HexColor('#F1E4FA'),
            ),
          ),

          // Boost Column
          Expanded(
            child: Icon(
              Icons.check,
              size: 18.sp,
              color: boost
                  ? (_activePage == 1
                      ? HexColor('#AF52DE')
                      : HexColor('#F1E4FA'))
                  : HexColor('#F1E4FA'),
            ),
          ),
        ],
      ),
    );
  }
}
