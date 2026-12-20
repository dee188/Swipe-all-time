import 'package:appwrite/enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/appwrite_service.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/rich_text/rich_text_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';
import 'package:swipe/modules/authentication/views/widgets/onboarding_widgets_exporter.dart';
import 'package:swipe/modules/authentication/views/widgets/terms_of_service_text.dart';
import 'package:swipe/cores/others/remote_config.dart';

class OnboardingAuthMethodsScreen extends HookConsumerWidget {
  const OnboardingAuthMethodsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authViewModelProvider);
    final appWriteState = ref.watch(appWriteNotifierProvider);
    final appWriteNotifier = ref.read(appWriteNotifierProvider.notifier);
    final profileNotifier = ref.read(profileNotifierProvider.notifier);

    // Get remote config
    final remoteConfig = ref.watch(remoteConfigServiceProvider).getConfig();
    final showGoogleAuth = remoteConfig.enableGoogleAuth;
    final showAppleAuth = remoteConfig.enableAppleAuth;

    final bool isGoogleLoading = (appWriteState.isLoading &&
            appWriteState.currentProvider == OAuthProvider.google) ||
        (state.isLoadingSocialAuth &&
            appWriteState.currentProvider == OAuthProvider.google);

    final bool isAppleLoading = (appWriteState.isLoading &&
            appWriteState.currentProvider == OAuthProvider.apple) ||
        (state.isLoadingSocialAuth &&
            appWriteState.currentProvider == OAuthProvider.apple);

    void openTermsThenRun(VoidCallback onAgree) {
      profileNotifier.openAppTermsOfService(
        attachment: Column(
          children: [
            SwipeButton(
              width: 1.sw,
              text: "I agree to these terms",
              textColor: context.whiteColor,
              textFontWeight: FontWeight.w600,
              textSize: HelperFunctions.isTabletDevice(context) ? 10.sp : 16.sp,
              onClick: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context); // close modal
                }
                onAgree(); // execute original button action
              },
            ),
            addVerticalSpacing(20),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: TermsOfServiceBox(
                textColor: context.blackColor,
              ),
            ),
            addVerticalSpacing(40),
          ],
        ),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: context.pageBackgroundColor,
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Constants.pageHorizontalPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  addVerticalSpacing(40),
                  Image.asset(
                    AppImage.swipeHand,
                    height: HelperFunctions.getItemSize(
                      61,
                      15,
                    ),
                  ),
                  addVerticalSpacing(10),
                  CustomText(
                    text: "Just one click\naway!",
                    fontFamily: "Lato",
                    size: Constants.titleTextSize,
                    weight: FontWeight.w900,
                    letterSpacing: -1,
                    letterHeight: 1,
                    color: context.textWhiteColor,
                  ),
                  addVerticalSpacing(1.sh * .1),

                  /// 🔹 Google Login
                  if (showGoogleAuth) ...[
                    AuthMethodButton(
                      label: "Create Account with Google",
                      svgPath: AppImage.googleIcon,
                      isLoading: isGoogleLoading,
                      iconSize: 20,
                      onTapped: () {
                        if (isGoogleLoading || isAppleLoading) return;
                        openTermsThenRun(() {
                          log.d("✅ Proceeding with Google Sign-In...");
                          appWriteNotifier
                              .signInWithProvider(OAuthProvider.google);
                        });
                      },
                    ),
                    addVerticalSpacing(10),
                  ],

                  /// 🔹 Apple Login
                  if (showAppleAuth) ...[
                    AuthMethodButton(
                      label: "Create Account with Apple",
                      svgPath: AppImage.appleIcon,
                      iconSize: 24.sp,
                      isLoading: isAppleLoading,
                      onTapped: () {
                        if (isAppleLoading || isGoogleLoading) return;
                        openTermsThenRun(() {
                          log.d("✅ Proceeding with Apple Sign-In...");
                          appWriteNotifier
                              .signInWithProvider(OAuthProvider.apple);
                        });
                      },
                    ),
                    addVerticalSpacing(15),
                  ],

                  // Show divider only if at least one social auth is enabled
                  if (showGoogleAuth || showAppleAuth) ...[
                    OrDividerLine(),
                    addVerticalSpacing(15),
                  ],

                  /// 🔹 Mobile Number Login
                  SwipeButton(
                    width: 200,
                    textSize:
                        HelperFunctions.isTabletDevice(context) ? 11.sp : 16.sp,
                    text: "Use mobile number",
                    textColor: context.textColor,
                    color: context.textWhiteColor,
                    textFontWeight: FontWeight.w600,
                    onClick: () {
                      openTermsThenRun(() {
                        log.d("✅ Proceeding with Phone Registration...");
                        Get.offNamed(Routes.onboardingPhoneRegScreen);
                      });
                    },
                  ),
                  addVerticalSpacing(1.sh * .05),
                  Align(
                    alignment: Alignment.center,
                    child: RichTextWidget(
                      texts: [
                        BaseText(
                          text: "Already have an account? ",
                          style: GoogleFonts.lato(
                            fontSize: HelperFunctions.getItemSize(
                              16,
                              4,
                            ),
                            color: context.textWhiteColor,
                          ),
                        ),
                        LinkText(
                          text: "Sign in",
                          style: GoogleFonts.lato(
                            fontSize: HelperFunctions.getItemSize(
                              16,
                              4,
                            ),
                            fontWeight: FontWeight.w700,
                            color: context.secondaryColor,
                          ),
                          onTapped: () {
                            Get.toNamed(
                              Routes.loginMainScreen,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  addVerticalSpacing(30),
                  TermsOfServiceBox(
                    textColor: context.whiteColor,
                  ),
                  addVerticalSpacing(1.sh * .1),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
