import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/data/state/auth_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/local_data/text_controller_constants.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/rich_text/rich_text_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../domain/view_model/notifier/text_controllers.dart';

class OnboardingOTPInputView extends StatefulHookConsumerWidget {
  const OnboardingOTPInputView({super.key});

  @override
  ConsumerState<OnboardingOTPInputView> createState() =>
      _OnboardingOTPInputViewState();
}

class _OnboardingOTPInputViewState
    extends ConsumerState<OnboardingOTPInputView> {
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  String _phoneNumber = '';
  bool _canProceed = false;

  @override
  void initState() {
    super.initState();
    final phoneNumber = ref
        .read(
          textControllersProvider.notifier,
        )
        .getTextController(
          TextControllerStrings.phoneNumber,
        );
    _phoneNumber = _phoneController.text = phoneNumber.text.trim();

    _otpController.addListener(_validateOtp);
  }

  void _validateOtp() {
    final otp = _otpController.text.trim();

    setState(() {
      _canProceed = otp.length == 6;
    });
  }

  @override
  void dispose() {
    _otpController.removeListener(_validateOtp);
    _otpController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _resendOtp() {
    final notifier = ref.read(authViewModelProvider.notifier);

    // Simulate resend OTP logic
    log.d("Resending OTP to $_phoneNumber");
    notifier.sendOtp(phone: _phoneNumber);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authViewModelProvider);
    final notifier = ref.read(authViewModelProvider.notifier);

    if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          notifier.clearErrorMessage();
        }
      });
    }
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
      body: Padding(
        padding:
            EdgeInsets.symmetric(horizontal: Constants.pageHorizontalPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            _buildVerifyButton(
              context,
              state,
              notifier,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        addVerticalSpacing(10),
        CustomText(
          text: "We sent you a code, did you get it?",
          fontFamily: "Lato",
          letterHeight: 1.1,
          weight: FontWeight.w700,
          letterSpacing: -1,
          size: HelperFunctions.isTabletDevice(context)
              ? 22.sp
              : HelperFunctions.getItemSize(38.sp, 13.sp),
        ),
        addVerticalSpacing(10),
        Align(
          alignment: Alignment.centerLeft,
          child: RichTextWidget(
            texts: [
              BaseText(
                text: "Hello! we sent a code to ",
                style: GoogleFonts.lato(color: context.textGreyColor),
              ),
              BaseText(
                text: _phoneNumber,
                style: GoogleFonts.lato(
                  color: context.isDarkMode
                      ? context.secondaryColor
                      : context.primaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              BaseText(
                text: " Enter the code below. Is the number correct?",
                style: GoogleFonts.lato(color: context.textGreyColor),
              ),
            ],
          ),
        ),
        addVerticalSpacing(10),
        CustomTextButton(
          text: "Change Number",
          textDecoration: TextDecoration.underline,
          textSize: HelperFunctions.isTabletDevice(context) ? 12 : 14,
          color: context.isDarkMode ? context.secondaryColor : null,
          weight: FontWeight.w700,
          onClick: () => Get.back(),
        ),
        addVerticalSpacing(20),
        OtpBoxBuilder(
          onChanged: (otp) {
            _otpController.text = otp ?? '';
            log.d("OTP entered: ${_otpController.text}");
          },
        ),
        addVerticalSpacing(20),
        CustomTextButton(
          text: "Didn’t get the code?",
          textDecoration: TextDecoration.underline,
          textSize: HelperFunctions.isTabletDevice(context) ? 12 : 14,
          color: context.isDarkMode ? context.secondaryColor : null,
          weight: FontWeight.w700,
          onClick: _resendOtp,
        ),
        addVerticalSpacing(20),
      ],
    );
  }

  Widget _buildVerifyButton(
    BuildContext context,
    AuthViewState state,
    AuthViewModel notifier,
  ) {
    return Column(
      children: [
        SwipeButton(
          width: 200,
          text: "Verify number",
          textColor: context.whiteColor,
          textFontWeight: FontWeight.w600,
          loading: state.isVerfiyingOtp,
          onClick: _canProceed ? () => _verifyOtp(context, notifier) : null,
        ),
        addVerticalSpacing(40),
      ],
    );
  }

  void _verifyOtp(
    BuildContext context,
    AuthViewModel notifier,
  ) async {
    log.d("OTP Verified for: $_phoneNumber");
    await notifier.verifyOtp(
      context,
      phone: _phoneNumber,
      otpCode: _otpController.text.trim(),
    );
  }
}
