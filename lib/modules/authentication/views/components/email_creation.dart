import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/local_data_exporter.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/phone_verify.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';

class EmailCreationScreen extends HookConsumerWidget {
  const EmailCreationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authViewModelProvider);
    final notifier = ref.read(authViewModelProvider.notifier);

    useEffect(() {
      Future.microtask(() {
        ref.read(globalBuildContextProvider.notifier).state = context;
        LocalDataHandler.storeData(
            itemKey: LocalDataString.stillOnboarding, data: true);
      });
      return null;
    }, []);

    final emailCtrl = ref
        .watch(
          textControllersProvider.notifier,
        )
        .getTextController(
          TextControllerStrings.email,
        );
    String? passwordErrorText =
        ref.watch(phoneVerificationProvider).passwordValid;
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                addVerticalSpacing(10),
                CustomText(
                  text: "What’s your email address?",
                  fontFamily: "Lato",
                  letterHeight: 1.1,
                  weight: FontWeight.w700,
                  letterSpacing: -1,
                  size: HelperFunctions.isTabletDevice(context)
                      ? 22.sp
                      : HelperFunctions.getItemSize(
                          38.sp,
                          13.sp,
                        ),
                ),
                addVerticalSpacing(10),
                CustomText(
                  text:
                      "We use this to recover your account if you can not login.",
                  fontFamily: "Lato",
                  letterHeight: 1.1,
                  color: context.textGreyColor,
                  size: HelperFunctions.isTabletDevice(context) ? 12 : 16,
                ).paddingOnly(right: 20),
                addVerticalSpacing(20),
                CustomLabelTextField(
                  hintText: "Email address",
                  textCtrl: emailCtrl,
                  onChange: (val) {
                    ref
                        .read(
                          phoneVerificationProvider.notifier,
                        )
                        .validateEmail(
                          val ?? "",
                        );
                  },
                ),
                if (passwordErrorText!.isNotEmpty)
                  CustomText(
                    text: passwordErrorText,
                    color: Colors.red,
                    size: 12.sp,
                    fontFamily: "Alata",
                  ),
              ],
            ),
            Column(
              children: [
                SwipeButton(
                  width: 200.w,
                  text: "Continue",
                  textColor: context.whiteColor,
                  textFontWeight: FontWeight.w600,
                  loading: state.isUpdatingEmail,
                  onClick:
                      (passwordErrorText.isEmpty && emailCtrl.text.isNotEmpty)
                          ? () {
                              // ref.read(onboardingCreateEmailProvider);
                              _updateEmail(
                                context,
                                notifier: notifier,
                                email: emailCtrl.text.trim(),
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

void _updateEmail(
  BuildContext context, {
  required AuthViewModel notifier,
  required String email,
}) async {
  await notifier.updateEmail(
    context,
    email: email,
  );
}
