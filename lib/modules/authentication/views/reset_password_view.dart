import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/data/state/auth_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/phone_verify.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';

import 'components/create_password.dart';

class ResetPasswordView extends StatefulHookConsumerWidget {
  const ResetPasswordView({super.key});

  @override
  ConsumerState<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends ConsumerState<ResetPasswordView> {
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _canProceed = false;
  bool _passwordsMatch = true;

  @override
  void initState() {
    super.initState();
    _otpController.addListener(_validateFields);
    _passwordController.addListener(_validateFields);
    _confirmPasswordController.addListener(_validateFields);
  }

  @override
  void dispose() {
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _validateFields() {
    final otpValid = _otpController.text.trim().length >= 4;
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    final passwordValid = password.isNotEmpty;
    final match = password == confirmPassword;

    setState(() {
      _passwordsMatch = match;
      _canProceed = otpValid && passwordValid && match;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authViewModelProvider);
    final notifier = ref.read(authViewModelProvider.notifier);

    // External controllers
    final controllerNotifier = ref.read(textControllersProvider.notifier);
    final phoneController =
        controllerNotifier.getTextController(TextControllerStrings.phoneNumber);

    // Password validation error from provider
    final passwordErrorText =
        ref.watch(phoneVerificationProvider).passwordValid ?? '';

    // Store global context
    useEffect(() {
      Future.microtask(() {
        ref.read(globalBuildContextProvider.notifier).state = context;
      });
      return null;
    }, []);

    return Scaffold(
      backgroundColor: context.backgroundColor,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: Icon(
            Icons.arrow_back,
            color: context.primaryColor,
            size: 24.sp,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              _buildForm(
                context,
                _otpController,
                passwordErrorText,
              ),
              SizedBox(height: 1.sh * .2),
              _buildResetButton(
                context,
                notifier,
                state,
                phoneController,
                _otpController,
              ),
              addVerticalSpacing(40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        addVerticalSpacing(AppSpacing.small),
        CustomText(
          text: "Reset password",
          fontFamily: "Lato",
          weight: FontWeight.w700,
          size: 35.sp,
          letterSpacing: -1.2,
          color: context.blackColor,
        ),
        SizedBox(
          width: 1.sw * .8.w,
          child: CustomText(
            text:
                "A 4-digit code has been sent to your registered phone number.",
            letterSpacing: -.5,
            letterHeight: 1.2,
            color: context.textGreyColor,
            size: 14.sp,
          ),
        ),
        addVerticalSpacing(20),
      ],
    );
  }

  Widget _buildForm(BuildContext context, TextEditingController otpController,
      String passwordErrorText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomLabelTextField(
          hintText: "Enter OTP",
          textCtrl: otpController,
          isNumber: true,
          textInputForm: [LengthLimitingTextInputFormatter(6)],
          onChange: (_) => _validateFields(),
        ),
        addVerticalSpacing(AppSpacing.medium),
        CustomLabelTextField(
          hintText: "New password",
          textCtrl: _passwordController,
          isPassword: true,
          onChange: (val) {
            ref
                .read(phoneVerificationProvider.notifier)
                .validatePassword(val ?? '');
            _validateFields();
          },
        ),
        if (passwordErrorText.isNotEmpty)
          CustomText(
            text: passwordErrorText,
            color: Colors.red,
            size: 12.sp,
          ),
        addVerticalSpacing(AppSpacing.medium),
        CustomLabelTextField(
          hintText: "Confirm password",
          textCtrl: _confirmPasswordController,
          isPassword: true,
          onChange: (_) => _validateFields(),
        ),
        if (!_passwordsMatch)
          CustomText(
            text: "Passwords do not match",
            color: Colors.red,
            size: 12,
          ),
        addVerticalSpacing(AppSpacing.medium),
        PasswordInfoBox(),
      ],
    );
  }

  Widget _buildResetButton(
    BuildContext context,
    AuthViewModel notifier,
    AuthViewState state,
    TextEditingController phoneController,
    TextEditingController otpController,
  ) {
    return SwipeButton(
      width: 200,
      text: "Reset Password",
      textColor: context.isDarkMode ? context.violetColor : null,
      loading: state.isResettingPassword,
      onClick: _canProceed
          ? () {
              notifier.resetPassword(
                context,
                phone: phoneController.text.trim(),
                code: otpController.text.trim(),
                password: _passwordController.text.trim(),
                confirmPassword: _confirmPasswordController.text.trim(),
              );
            }
          : null,
    );
  }
}
