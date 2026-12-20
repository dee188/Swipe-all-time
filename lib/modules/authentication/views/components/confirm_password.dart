import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/local_data/text_controller_constants.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../domain/view_model/notifier/text_controllers.dart';

class ConfirmPasswordScreen extends StatefulHookConsumerWidget {
  const ConfirmPasswordScreen({super.key});

  @override
  ConsumerState<ConfirmPasswordScreen> createState() =>
      _ConfirmPasswordScreenState();
}

class _ConfirmPasswordScreenState extends ConsumerState<ConfirmPasswordScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String phoneNumber = '';
  String passworCtrl = '';
  bool _canProceed = false;

  @override
  void initState() {
    super.initState();
    final phoneNum = ref
        .read(
          textControllersProvider.notifier,
        )
        .getTextController(
          TextControllerStrings.phoneNumber,
        );
    phoneNumber = _phoneController.text = phoneNum.text.trim();

    final passCtrl = ref
        .read(
          textControllersProvider.notifier,
        )
        .getTextController(
          TextControllerStrings.password,
        );
    passworCtrl = _passwordController.text = passCtrl.text.trim();

    _confirmPasswordController.addListener(_validateField);
  }

  void _validateField() {
    final password = _passwordController.text.trim();
    final confirmPass = _confirmPasswordController.text.trim();

    setState(() {
      _canProceed = password.isNotEmpty && confirmPass.isNotEmpty;
    });
  }

  @override
  void dispose() {
    _confirmPasswordController.removeListener(_validateField);
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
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
                  text: "Confirm your password",
                  fontFamily: "Lato",
                  letterHeight: 1.1,
                  weight: FontWeight.w700,
                  letterSpacing: -1,
                  size: HelperFunctions.isTabletDevice(context)
                      ? 22
                      : HelperFunctions.getItemSize(38, 13),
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
                  hintText: "Input password",
                  textCtrl: _passwordController,
                  isReadOnly: true,
                  isPassword: true,
                ),
                addVerticalSpacing(15),
                CustomLabelTextField(
                  hintText: "Confirm password",
                  textCtrl: _confirmPasswordController,
                  isPassword: true,
                  onChange: (val) {
                    _validateField;
                  },
                ),
                if (_confirmPasswordController.text != _passwordController.text)
                  CustomText(
                    text: "Password mismatch",
                    color: Colors.red,
                    size: 12.sp,
                    fontFamily: "Alata",
                  ),
              ],
            ),
            // 7385 178431
            Column(
              children: [
                SwipeButton(
                  width: 200,
                  text: "Create password",
                  textColor: context.whiteColor,
                  textFontWeight: FontWeight.w600,
                  loading: state.isCreatingAccount,
                  onClick: _canProceed
                      ? () => createPassword(context, notifier)
                      : null,
                ),
                25.verticalSpace,
              ],
            ),
          ],
        ),
      ),
    );
  }

  void createPassword(BuildContext context, AuthViewModel notifier) {
    // ref
    //     .read(
    //       phoneVerificationProvider.notifier,
    //     )
    //     .createPassword();
    notifier.createAccount(
      context,
      phone: _phoneController.text.trim(),
      password: _passwordController.text.trim(),
      confirmPassword: _confirmPasswordController.text.trim(),
    );
  }
}
