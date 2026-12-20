import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/modules/authentication/data/state/auth_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/local_data/text_controller_constants.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/utils/providers/context_contants.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/phone_number_formatter/formatted_phone_box.dart';
import '../../../../core/widget/spacer.dart';
import '../../domain/view_model/notifier/phone_verify_can_proceed.dart';
import '../../domain/view_model/notifier/text_controllers.dart';

class OnboardingPhoneNumberInputView extends StatefulHookConsumerWidget {
  const OnboardingPhoneNumberInputView({super.key});

  @override
  ConsumerState<OnboardingPhoneNumberInputView> createState() =>
      _OnboardingPhoneNumberInputViewState();
}

class _OnboardingPhoneNumberInputViewState
    extends ConsumerState<OnboardingPhoneNumberInputView> {
  late TextEditingController _phoneController;
  bool _canProceed = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(canProceedProvider);
      ref.read(globalBuildContextProvider.notifier).state = context;
      ref
          .read(textControllersProvider.notifier)
          .initializeTextController([TextControllerStrings.otpCode]);
    });

    _phoneController = ref
        .read(textControllersProvider.notifier)
        .getTextController(TextControllerStrings.phoneNumber);

    _phoneController.addListener(_validatePhone);
  }

  void _validatePhone() {
    final phone = _phoneController.text.trim();

    setState(() {
      _canProceed = phone.isNotEmpty;
    });
  }

  @override
  void dispose() {
    _phoneController.removeListener(_validatePhone);
    super.dispose();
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
          children: [
            _buildHeader(context),
            _buildVerifyButton(state, notifier),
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
          text: "What’s your number?",
          fontFamily: "Lato",
          letterHeight: 1.1,
          weight: FontWeight.w700,
          letterSpacing: -1,
          size: HelperFunctions.isTabletDevice(context)
              ? 24.sp
              : HelperFunctions.getItemSize(38.sp, 13.sp),
        ),
        addVerticalSpacing(10),
        CustomText(
          text:
              "Our commitment to authenticity ensures that everyone on Swipe is real and verified.",
          color: context.textGreyColor,
          size: HelperFunctions.isTabletDevice(context)
              ? 12.sp
              : HelperFunctions.getItemSize(14.sp, 9.sp),
        ),
        addVerticalSpacing(10),
        FormattedPhoneNumberBox(
          onNumberChange: (val) {
            _phoneController.text = val.phoneNumber ?? '';
          },
        ),
      ],
    );
  }

  Widget _buildVerifyButton(
    AuthViewState state,
    AuthViewModel notifier,
  ) {
    return Column(
      children: [
        SwipeButton(
          width: 1.sw,
          text: "Verify number",
          textColor: context.whiteColor,
          textFontWeight: FontWeight.w600,
          loading: state.isSendingOtp || state.isSysAuthLoading,
          onClick: _canProceed
              ? () {
                  notifier.sendOtp(
                    phone: _phoneController.text.trim(),
                  );
                }
              : null,
        ),
        addVerticalSpacing(40),
      ],
    );
  }
}
