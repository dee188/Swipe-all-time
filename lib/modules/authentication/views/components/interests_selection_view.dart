import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/local_data_exporter.dart';
import 'package:swipe/core/utils/constants/string_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/bottom_button_stack.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/rich_text/rich_text_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/data/state/profile_user_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';
import 'package:swipe/modules/authentication/views/widgets/interest_selector_builder.dart';

class InterestsSelectionView extends HookConsumerWidget {
  const InterestsSelectionView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authViewModelProvider);
    final notifier = ref.read(authViewModelProvider.notifier);

    final bool isUpdating = Get.arguments ?? false;
    useEffect(() {
      Future.microtask(() {
        if (isUpdating) {
          ref.read(profileNotifierProvider.notifier).updateInterestList();
        }
      });
      return null;
    }, []);
    UserProfileState userState = ref.watch(profileNotifierProvider);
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
            text: '5 / 7',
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: Constants.pageHorizontalPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              addVerticalSpacing(10),
              CustomText(
                text: "What are your interests?",
                fontFamily: "Lato",
                letterHeight: 1.1,
                weight: FontWeight.w700,
                letterSpacing: -1,
                size: HelperFunctions.isTabletDevice(context)
                    ? 22.sp
                    : HelperFunctions.getItemSize(38, 13),
              ),
              addVerticalSpacing(10),
              SizedBox(
                width: 325.w,
                child: CustomText(
                  text:
                      "Feel free to pick up to 7 things you love. It will help you match with others who share the same interests.",
                  fontFamily: "Lato",
                  letterHeight: 1.3,
                  letterSpacing: -0.4,
                  size: HelperFunctions.isTabletDevice(context) ? 12 : 14,
                  color: context.textGreyColor,
                ),
              ),
              addVerticalSpacing(20),
              Stack(
                children: [
                  InterestSelectorBuilder(
                    items: interests,
                    selectedSubItems: userState.interests ?? [],
                    onSelect: (interest) {
                      ref
                          .read(profileNotifierProvider.notifier)
                          .updateProfileState({
                        "interests": interest,
                      });
                    },
                  ),
                  if (userState.interests?.isNotEmpty ?? false)
                    Positioned(
                      top: 0,
                      right: 10,
                      child: RichTextWidget(
                        texts: [
                          BaseText(
                            text: "${userState.interests!.length}/",
                            style:
                                GoogleFonts.lato(color: context.textGreyColor),
                          ),
                          BaseText(
                            text: "7",
                            style: GoogleFonts.lato(
                              color: context.blackColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              addVerticalSpacing(100), // space before bottom nav button
            ],
          ),
        ),
      ),
      bottomNavigationBar: SwipeBottomStackButton(
        label: "Continue",
        loading: state.isUpdatingInterest,
        isClickable:
            userState.interests != null && userState.interests!.isNotEmpty,
        onClick: () {
          _updateInterest(
            context,
            notifier: notifier,
            interests: userState.interests!,
          );
          LocalDataHandler.storeData(
            itemKey: LocalDataString.lastOnboardingPath,
            data: Routes.ageDistancePrefScreen,
          );
        },
        // },
      ).paddingSymmetric(horizontal: 20),
    );
  }

  void _updateInterest(
    BuildContext context, {
    required AuthViewModel notifier,
    required List<String> interests,
  }) async {
    await notifier.updateInterest(
      context,
      interests: interests,
    );
  }
}
