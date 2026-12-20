import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/profile/views/components/account_widgets_exporter.dart';

class SuccessSubscriptionBottomSheetBox extends StatelessWidget {
  const SuccessSubscriptionBottomSheetBox({super.key});

  @override
  Widget build(BuildContext context) {
    final userEmail = HiveStorage.userEmail ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        addVerticalSpacing(AppSpacing.medium),
        AccountItemSessionBox(
          children: [
            Row(
              children: [
                Image.asset(
                  AppImage.handLogo2,
                  height: 40.h,
                ),
                addHorizontalSpacing(AppSpacing.medium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomText(
                        text: "1 month Premium subscription",
                        size: 15.sp,
                        weight: FontWeight.w600,
                        color: context.blackColor,
                        fontFamily: "Lato",
                      ),
                      // addVerticalSpacing(AppSpacing.small),
                      CustomText(
                        text: "Swipe: Dating\nSubscription: ",
                        size: 12.sp,
                        color:
                            context.textSecondaryColor.withValues(alpha: 0.6),
                        fontFamily: "Lato",
                      ),
                    ],
                  ),
                ),
              ],
            ),
            addVerticalSpacing(AppSpacing.medium),
            Divider(
              height: 0,
              thickness: .89,
              color: HexColor("#BFCFE3"),
            ),
            addVerticalSpacing(AppSpacing.large),
            Align(
              alignment: Alignment.centerLeft,
              child: CustomText(
                text:
                    "${formatMoney(amount: "15.15", digitDecimal: 2, currency: 'USD')} per month",
                size: 14.21,
                fontFamily: "Lato",
                weight: FontWeight.w600,
                color: context.blackColor,
              ),
            ),
            addVerticalSpacing(AppSpacing.medium),
            Divider(
              height: 0,
              thickness: .89,
              color: HexColor("#BFCFE3"),
            ),
            addVerticalSpacing(AppSpacing.large),
            Align(
              alignment: Alignment.centerLeft,
              child: CustomText(
                text:
                    "Cancel at any time in settings > Apple Account at least one day before each renewal date. Plan automatically renews until cancelled.",
                size: 14.21,
                fontFamily: "Lato",
                color: context.blackColor,
              ),
            ),
            addVerticalSpacing(AppSpacing.medium),
            Divider(
              height: 0,
              thickness: .89,
              color: HexColor("#BFCFE3"),
            ),
            addVerticalSpacing(AppSpacing.large),
            if (userEmail.isNotEmpty || userEmail != '')
              Align(
                alignment: Alignment.centerLeft,
                child: CustomText(
                  text: "Account: $userEmail",
                  size: 14.21,
                  fontFamily: "Lato",
                  color: context.ashColor,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class PaymentSuccessTopChild extends StatelessWidget {
  const PaymentSuccessTopChild({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset(
          AppImage.appleIcon,
          colorFilter: ColorFilter.mode(
            context.blackColor,
            BlendMode.srcIn,
          ),
          height: 23.h,
        ),
        addHorizontalSpacing(AppSpacing.xSmall),
        CustomText(
          text: "Pay",
          color: context.blackColor,
          size: 20.sp,
          weight: FontWeight.w500,
        )
      ],
    );
  }
}
