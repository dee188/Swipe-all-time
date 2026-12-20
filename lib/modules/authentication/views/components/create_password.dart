import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/local_data/text_controller_constants.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../domain/view_model/notifier/phone_verify.dart';
import '../../domain/view_model/notifier/text_controllers.dart';

class CreatePasswordScreen extends HookConsumerWidget {
  const CreatePasswordScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String? passwordErrorText =
        ref.watch(phoneVerificationProvider).passwordValid;
    useEffect(
      () {
        Future.microtask(() {
          ref
              .read(textControllersProvider.notifier)
              .getTextController(
                TextControllerStrings.password,
              )
              .clear();
        });
        return null;
      },
      [],
    );
    return Scaffold(
      backgroundColor: context.backgroundColor,
      resizeToAvoidBottomInset: false,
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
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CustomText(
                text: "Let’s create a \npassword",
                fontFamily: "Lato",
                letterHeight: 1.1,
                weight: FontWeight.w700,
                letterSpacing: -1,
                size: HelperFunctions.isTabletDevice(context)
                    ? 20.sp
                    : HelperFunctions.getItemSize(
                        38.sp,
                        13.sp,
                      ),
              ),
              addVerticalSpacing(10),
              CustomText(
                text: "Secure your account with a strong password 🔐.",
                fontFamily: "Lato",
                letterHeight: 1.1,
                size: HelperFunctions.isTabletDevice(context) ? 10 : 16,
                color: context.textGreyColor,
              ),
              addVerticalSpacing(20),
              CustomLabelTextField(
                hintText: "input password",
                textCtrl: ref
                    .read(textControllersProvider.notifier)
                    .getTextController(
                      TextControllerStrings.password,
                    ),
                isPassword: true,
                onChange: (val) {
                  ref
                      .read(
                        phoneVerificationProvider.notifier,
                      )
                      .validatePassword(
                        val ?? "",
                      );
                },
              ),
              if (passwordErrorText!.isNotEmpty)
                CustomText(
                  text: passwordErrorText,
                  color: Colors.red,
                  size: HelperFunctions.isTabletDevice(context) ? 10 : 12,
                  fontFamily: "Lato",
                ),
              PasswordInfoBox(),
            ]),
            Column(
              children: [
                SwipeButton(
                  width: 200.w,
                  text: "Create password",
                  textColor: context.whiteColor,
                  textFontWeight: FontWeight.w600,
                  onClick: (passwordErrorText.isEmpty)
                      ? () {
                          Get.toNamed(
                            Routes.confirmPasswordScreen,
                          );
                        }
                      : null,
                ),
                addVerticalSpacing(40),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PasswordInfoBox extends StatelessWidget {
  const PasswordInfoBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        addVerticalSpacing(20),
        CustomText(
          text: "Password must contain:",
          color: context.ashColor,
          fontFamily: "Alata",
        ),
        addVerticalSpacing(5),
        CustomText(
          text: "• 6 characters",
          color: context.ashColor,
          fontFamily: "Alata",
          size: HelperFunctions.isTabletDevice(context) ? 10 : 12,
        ),
        addVerticalSpacing(5),
        CustomText(
          text: "• Upper case",
          color: context.ashColor,
          fontFamily: "Lato",
          size: HelperFunctions.isTabletDevice(context) ? 10 : 12,
        ),
        addVerticalSpacing(5),
        CustomText(
          text: "• Lower case",
          color: context.ashColor,
          fontFamily: "Lato",
          size: HelperFunctions.isTabletDevice(context) ? 10 : 12,
        ),
        addVerticalSpacing(5),
        CustomText(
          text: "• Number",
          color: context.ashColor,
          fontFamily: "Lato",
          size: HelperFunctions.isTabletDevice(context) ? 10 : 12,
        ),
        addVerticalSpacing(5),
        CustomText(
          text: "• Special character",
          color: context.ashColor,
          fontFamily: "Lato",
          size: HelperFunctions.isTabletDevice(context) ? 10 : 12,
        ),
      ],
    );
  }
}
