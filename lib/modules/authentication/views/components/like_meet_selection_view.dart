import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/local_data_exporter.dart';
import 'package:swipe/core/utils/constants/string_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/data/state/profile_user_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';

class LikeMeetSelectionView extends HookConsumerWidget {
  const LikeMeetSelectionView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    UserProfileState userState = ref.watch(profileNotifierProvider);
    final state = ref.watch(authViewModelProvider);
    final notifier = ref.read(authViewModelProvider.notifier);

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
          CustomText(
            text: '1 / 7',
            fontFamily: "Lato",
            letterHeight: 1.1,
            weight: FontWeight.w500,
            letterSpacing: -1,
            size: 20.sp,
            color: context.textGreyColor,
          ).paddingOnly(
            right: Constants.pageHorizontalPadding,
          ),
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
              text: "Who are you \ninterested in?",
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
                text: "Feel free to select an option.",
                fontFamily: "Lato",
                letterHeight: 1.3,
                letterSpacing: -0.4,
                color: context.textGreyColor,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    CustomRadioSelectorBuilder(
                      items: likeMeets,
                      activeItems: [userState.likeMeets ?? ''],
                      onSelected: (likeMeet) {
                        ref
                            .read(profileNotifierProvider.notifier)
                            .updateProfileState({
                          "likeMeets": likeMeet,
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
            loading: state.isUpdatingGenderPreference,
            textFontWeight: FontWeight.w600,
            onClick:
                userState.likeMeets != null && userState.likeMeets!.isNotEmpty
                    ? () {
                        _updateGenderPreference(
                          context,
                          notifier: notifier,
                          genderPreference: userState.likeMeets!,
                        );
                        LocalDataHandler.storeData(
                          itemKey: LocalDataString.lastOnboardingPath,
                          data: Routes.religionSelectionScreen,
                        );
                      }
                    : null,
          ),
          addVerticalSpacing(20),
        ],
      ).paddingSymmetric(horizontal: 20),
    );
  }

  void _updateGenderPreference(
    BuildContext context, {
    required AuthViewModel notifier,
    required String genderPreference,
  }) async {
    await notifier.updateGenderPreference(
      context,
      genderPreference: genderPreference,
    );
  }
}
