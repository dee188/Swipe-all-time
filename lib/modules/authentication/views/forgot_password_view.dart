import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/phone_number_formatter/formatted_phone_box.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/data/state/auth_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';

class ForgetPasswordView extends HookConsumerWidget {
  const ForgetPasswordView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authViewModelProvider);
    final notifier = ref.read(authViewModelProvider.notifier);

    final phoneController = ref
        .read(textControllersProvider.notifier)
        .getTextController(TextControllerStrings.phoneNumber);

    /// ✅ Hook for rebuilds
    final canProceed = useState(false);

    void checker() {
      canProceed.value = GetUtils.isPhoneNumber(phoneController.text.trim());
    }

    useEffect(() {
      phoneController.addListener(checker);
      return () => phoneController.removeListener(checker);
    }, [phoneController]);

    useEffect(() {
      Future.microtask(() {
        ref.read(globalBuildContextProvider.notifier).state = context;
      });
      return null;
    }, []);

    ref.listen<AuthViewState>(authViewModelProvider, (prev, next) {
      // Only react when name process finishes
      if (next.isForgotPassLoading == true) {
        HelperFunctions.openBottomSheetLoader(
          "Verifying Number",
          "Please wait while we verify your phone number.",
        );
      } else if (prev?.isForgotPassLoading == true &&
          next.isForgotPassLoading == false) {
        if (next.responseModel != null) {
          Get.toNamed(Routes.resetPasswordScreen);
        } else if (next.errorMessage != null) {
          ToastNotification.showCustomNotification(
            context,
            isSuccess: false,
            subTitle: next.errorMessage!,
            title: 'Error!',
          );

          // Clear the error message so it doesn’t repeat
          ref.read(authViewModelProvider.notifier).clearErrorMessage();
        }
      }
    });

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        /// ✅ Hide keyboard when tapping outside input
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  addVerticalSpacing(10),
                  CustomText(
                    text: "Let’s help you get your password.",
                    fontFamily: "Lato",
                    weight: FontWeight.w700,
                    size: 38,
                    letterHeight: 1,
                    letterSpacing: -1.2,
                    color: context.blackColor,
                  ),
                  addVerticalSpacing(10),
                  SizedBox(
                    width: 345.w,
                    child: CustomText(
                      text:
                          "Enter your phone number used during registration process and a 4 - digit code will be sent to you",
                      letterSpacing: -0.5,
                      letterHeight: 1.2,
                      color: context.textGreyColor,
                    ),
                  ),
                  addVerticalSpacing(20),
                  FormattedPhoneNumberBox(
                    onNumberChange: (val) {
                      phoneController.text = val.phoneNumber ?? '';
                    },
                  ),
                ],
              ),
              Column(
                children: [
                  SwipeButton(
                    width: 200,
                    text: "Verify number",
                    textColor: context.isDarkMode ? context.violetColor : null,
                    loading:
                        state.isSysAuthLoading || state.isForgotPassLoading,
                    onClick: canProceed.value
                        ? () {
                            notifier.forgotPassword(
                              context,
                              phone: phoneController.text,
                            );
                          }
                        : null, // ✅ button disables if invalid
                  ),
                  addVerticalSpacing(30),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
