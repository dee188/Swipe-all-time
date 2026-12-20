import 'package:appwrite/enums.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/appwrite_service.dart';
import 'package:swipe/core/local_data/local_data_exporter.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/phone_number_formatter/formatted_phone_box.dart';
import 'package:swipe/core/widget/rich_text/rich_text_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/data/state/auth_state.dart';
import 'package:swipe/modules/authentication/domain/view_state/app_write_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/authentication/views/widgets/auth_method_button.dart';
import 'package:swipe/cores/others/remote_config.dart';

class LoginMainView extends HookConsumerWidget {
  const LoginMainView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // controllers via hooks
    final phoneController = useTextEditingController();
    final passwordController = useTextEditingController();

    // state via hooks
    final canProceed = useState(false);
    final rememberMe = useState(true);

    // watch providers
    final state = ref.watch(authViewModelProvider);
    final notifier = ref.read(authViewModelProvider.notifier);
    final appWriteState = ref.watch(appWriteNotifierProvider);
    final appWriteNotifier = ref.read(appWriteNotifierProvider.notifier);

    // listeners for field validation
    useEffect(() {
      void validateFields() {
        final phone = phoneController.text.trim();
        final password = passwordController.text.trim();
        canProceed.value = phone.isNotEmpty && password.isNotEmpty;
      }

      phoneController.addListener(validateFields);
      passwordController.addListener(validateFields);

      return () {
        phoneController.removeListener(validateFields);
        passwordController.removeListener(validateFields);
      };
    }, [phoneController, passwordController]);

    // debug pre-fill
    useEffect(() {
      if (kDebugMode) {
        log.d('LoginScreen build called');
        passwordController.text = 'password123';
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final authVM = ref.read(authViewModelProvider.notifier);
        authVM.sysAuth();
      });
      return null;
    }, const []);

    if (state.loginResponse != null) {
      log.d('Login response received: ${state.loginResponse}');
    }

    ref.listen<AuthViewState>(authViewModelProvider, (prev, next) {
      // Only react when login process finishes
      if (prev?.isLoggingIn == true && next.isLoggingIn == false) {
        if (next.loginResponse != null) {
          Get.offAllNamed(Routes.dashboardScreen);
          LocalDataHandler.storeData(
            itemKey: LocalDataString.stillOnboarding,
            data: false,
          );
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

    return Scaffold(
      backgroundColor: context.backgroundColor,
      resizeToAvoidBottomInset: true,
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
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              FormattedPhoneNumberBox(
                onNumberChange: (val) {
                  phoneController.text = val.phoneNumber ?? '';
                },
              ),
              addVerticalSpacing(15),
              CustomLabelTextField(
                hintText: "Enter password",
                textCtrl: passwordController,
                isPassword: true,
              ),
              addVerticalSpacing(15),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => rememberMe.value = !rememberMe.value,
                    child: Icon(
                      rememberMe.value
                          ? Icons.check_box
                          : Icons.check_box_outline_blank_outlined,
                      size: HelperFunctions.isTabletDevice(context)
                          ? 16.sp
                          : 24.sp,
                      color: rememberMe.value
                          ? (context.isDarkMode
                              ? context.blackColor.withValues(alpha: .6)
                              : context.primaryColor)
                          : context.blackColor.withValues(alpha: .5),
                    ),
                  ),
                  addHorizontalSpacing(5),
                  CustomText(
                    text: "Remember me",
                    fontFamily: "Lato",
                    color: context.blackColor.withValues(alpha: .5),
                  )
                ],
              ),
              addVerticalSpacing(40),
              _buildLoginButton(context, notifier, state, canProceed.value,
                  phoneController, passwordController),
              _buildAuthMethods(
                context,
                appWriteState,
                appWriteNotifier,
                state,
              ),
              _buildSignUpSection(context),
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
          text: "Login to your account",
          fontFamily: "Lato",
          weight: FontWeight.w700,
          size: HelperFunctions.isTabletDevice(context) ? 28.sp : 35.sp,
          letterSpacing: -1.2,
          color: context.blackColor,
        ),
        SizedBox(
          width: 345.w,
          child: CustomText(
            text:
                "Our commitment to authenticity ensures that everyone on Swipe is real and verified.",
            letterSpacing: -.5,
            letterHeight: 1.2,
            color: context.textGreyColor,
            size: HelperFunctions.isTabletDevice(context) ? 12.sp : 14.sp,
          ),
        ),
        addVerticalSpacing(20),
      ],
    );
  }

  Widget _buildLoginButton(
    BuildContext context,
    AuthViewModel notifier,
    AuthViewState state,
    bool canProceed,
    TextEditingController phoneCtrl,
    TextEditingController passwordCtrl,
  ) {
    return SwipeButton(
      width: 200,
      text: "Login",
      loading: state.isLoggingIn,
      textColor: context.isDarkMode ? context.violetColor : null,
      onClick: canProceed
          ? () => _login(notifier, phoneCtrl, passwordCtrl, context)
          : null,
    );
  }

  Widget _buildAuthMethods(
    BuildContext context,
    AppWriteState appWriteState,
    AppWriteNotifier appWriteNotifier,
    AuthViewState state,
  ) {
    final bool isGoogleLoading = (appWriteState.isLoading &&
            appWriteState.currentProvider == OAuthProvider.google) ||
        (state.isLoadingSocialAuth &&
            appWriteState.currentProvider == OAuthProvider.google);

    final bool isAppleLoading = (appWriteState.isLoading &&
            appWriteState.currentProvider == OAuthProvider.apple) ||
        (state.isLoadingSocialAuth &&
            appWriteState.currentProvider == OAuthProvider.apple);

    return Consumer(
      builder: (context, ref, child) {
        // Get remote config
        final remoteConfig = ref.watch(remoteConfigServiceProvider).getConfig();
        final showGoogleAuth = remoteConfig.enableGoogleAuth;
        final showAppleAuth = remoteConfig.enableAppleAuth;

        // If both are disabled, don't show the divider and social auth section
        if (!showGoogleAuth && !showAppleAuth) {
          return Column(
            children: [
              addVerticalSpacing(20),
              Center(
                child: CustomTextButton(
                  text: "Forgot password?",
                  onClick: () => Get.toNamed(Routes.forgetPasswordScreen),
                  color: context.isDarkMode ? context.secondaryColor : null,
                  weight: FontWeight.w500,
                ),
              ),
            ],
          );
        }

        return Column(
          children: [
            addVerticalSpacing(20),
            Center(
              child: CustomTextButton(
                text: "Forgot password?",
                onClick: () => Get.toNamed(Routes.forgetPasswordScreen),
                color: context.isDarkMode ? context.secondaryColor : null,
                weight: FontWeight.w500,
              ),
            ),
            addVerticalSpacing(15),
            OrDividerLine(textColor: context.blackColor),
            addVerticalSpacing(15),
            if (showGoogleAuth) ...[
              AuthMethodButton(
                label: "Continue with Google",
                svgPath: AppImage.googleIcon,
                borderColor: context.border2Color,
                textColor: context.blackColor,
                iconSize: 20.sp,
                isLoading: isGoogleLoading,
                onTapped: () {
                  if (!isGoogleLoading && !isAppleLoading) {
                    log.d("Google Sign-In tapped");
                    appWriteNotifier.signInWithProvider(OAuthProvider.google);
                  }
                },
              ),
              if (showAppleAuth) addVerticalSpacing(10),
            ],
            if (showAppleAuth)
              AuthMethodButton(
                label: "Continue with Apple",
                svgPath: AppImage.appleIcon,
                iconSize: 24.sp,
                borderColor: context.border2Color,
                textColor: context.blackColor,
                svgColor: context.blackColor,
                isLoading: isAppleLoading,
                onTapped: () {
                  if (!isAppleLoading && !isGoogleLoading) {
                    log.d("Apple Sign-In tapped");
                    appWriteNotifier.signInWithProvider(OAuthProvider.apple);
                  }
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildSignUpSection(BuildContext context) {
    return Column(
      children: [
        addVerticalSpacing(30),
        Center(
          child: RichTextWidget(
            texts: [
              BaseText(
                text: "Don’t have an account? ",
                style: GoogleFonts.lato(
                  color: context.ashColor,
                  fontSize:
                      HelperFunctions.isTabletDevice(context) ? 12.sp : 16.sp,
                ),
              ),
              LinkText(
                text: "Sign Up",
                style: GoogleFonts.lato(
                  color: context.isDarkMode
                      ? context.secondaryColor
                      : context.primaryColor,
                  decoration: TextDecoration.underline,
                  fontWeight: FontWeight.w800,
                  fontSize:
                      HelperFunctions.isTabletDevice(context) ? 12.sp : 16.sp,
                ),
                onTapped: () => Get.toNamed(Routes.onboardingAuthMethodScreen),
              ),
            ],
          ),
        ),
        addVerticalSpacing(AppSpacing.medium),
      ],
    );
  }

  void _login(
    AuthViewModel notifier,
    TextEditingController phoneCtrl,
    TextEditingController passwordCtrl,
    BuildContext context,
  ) {
    log.d("Attempting login with:");
    log.d("Phone: ${phoneCtrl.text}");
    log.d("Password: ${passwordCtrl.text}");

    notifier.login(
      context,
      phone: phoneCtrl.text.trim(),
      password: passwordCtrl.text.trim(),
    );
  }
}
