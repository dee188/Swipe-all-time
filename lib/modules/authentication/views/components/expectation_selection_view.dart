import 'package:appwrite/enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/appwrite_service.dart';
import 'package:swipe/core/local_data/local_data_exporter.dart';
import 'package:swipe/core/utils/constants/string_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';

class ExpectationSelectionView extends HookConsumerWidget {
  const ExpectationSelectionView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authViewModelProvider);
    final userState = ref.watch(profileNotifierProvider);
    final appWriteState = ref.watch(appWriteNotifierProvider);
    final appWriteNotifier = ref.read(appWriteNotifierProvider.notifier);

    final bool isAppleLoading = (appWriteState.isLoading &&
            appWriteState.currentProvider == OAuthProvider.apple) ||
        (state.isLoadingSocialAuth &&
            appWriteState.currentProvider == OAuthProvider.apple);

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
        actions: [
          BorderButton(
            label: "Skip",
            textColor: context.border2Color,
            borderColor: context.borderColor,
            loading: isAppleLoading,
            onTapped: () {
              appWriteNotifier.signInWithProvider(OAuthProvider.google);
            },
          ),
          addHorizontalSpacing(20),
        ],
      ),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            addVerticalSpacing(10),
            CustomText(
              text: "What are you hoping \nto find on Swipe?",
              fontFamily: "Lato",
              letterHeight: 1.1,
              weight: FontWeight.w700,
              letterSpacing: -1,
              size: HelperFunctions.isTabletDevice(context)
                  ? 22
                  : HelperFunctions.getItemSize(
                      38,
                      13,
                    ),
            ),
            addVerticalSpacing(10),
            SizedBox(
              width: 345.w,
              child: CustomText(
                text: "Choose the option that describes you most accurately",
                fontFamily: "Lato",
                letterHeight: 1.3,
                letterSpacing: -0.4,
                size: HelperFunctions.isTabletDevice(context) ? 12 : 14,
                color: context.textGreyColor,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    CustomRadioSelectorBuilder(
                      items: expectations,
                      activeItems: [userState.expectation ?? ""],
                      onSelected: (expectation) {
                        ref
                            .read(profileNotifierProvider.notifier)
                            .updateProfileState({
                          "expectation": expectation,
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwipeButton(
            width: 200,
            text: "Continue",
            textColor: context.buttonTextColor,
            textFontWeight: FontWeight.w600,
            onClick: userState.expectation != null
                ? () {
                    Get.toNamed(Routes.expectationSelectionScreen);
                    LocalDataHandler.storeData(
                      itemKey: LocalDataString.lastOnboardingPath,
                      data: Routes.expectationSelectionScreen,
                    );
                  }
                : null,
          ),
          addVerticalSpacing(20),
        ],
      ).paddingSymmetric(horizontal: 20),
    );
  }
}
