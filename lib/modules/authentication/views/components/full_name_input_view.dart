import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/local_data_exporter.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/data/state/auth_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';

class FullNameInputView extends HookConsumerWidget {
  const FullNameInputView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authViewModelProvider);
    final notifier = ref.read(authViewModelProvider.notifier);

    final ValueNotifier<bool> canProceed = useState(false);
    TextEditingController fullNameCtrl =
        ref.watch(textControllersProvider.notifier).getTextController(
              TextControllerStrings.fullName,
            );

    ref.listen<AuthViewState>(authViewModelProvider, (prev, next) {
      // Only react when name process finishes
      if (prev?.isUpdatingName == true && next.isUpdatingName == false) {
        if (next.responseModel != null) {
          Get.toNamed(Routes.dobSelectionScreen);
          LocalDataHandler.storeData(
            itemKey: LocalDataString.lastOnboardingPath,
            data: Routes.dobSelectionScreen,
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
                  text: "What’s your full \nname?",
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
                  width: 330.w,
                  child: CustomText(
                    text:
                        "Please note that you won’t be able to change this later",
                    fontFamily: "Lato",
                    letterHeight: 1.3,
                    size: HelperFunctions.isTabletDevice(context) ? 10 : 14,
                    color: context.textGreyColor,
                  ),
                ),
                addVerticalSpacing(20),
                CustomLabelTextField(
                  hintText: "Full name",
                  textCtrl: fullNameCtrl,
                  onChange: (val) {
                    canProceed.value = val?.trim().isNotEmpty ?? false;
                  },
                ),
              ],
            ),
            Column(
              children: [
                SwipeButton(
                  width: 1.sw,
                  text: "Continue",
                  loading: state.isUpdatingName,
                  textColor: context.buttonTextColor,
                  textFontWeight: FontWeight.w600,
                  onClick: canProceed.value
                      ? () {
                          _updateName(
                            context,
                            notifier: notifier,
                            name: fullNameCtrl.text.trim(),
                          );
                        }
                      : null,
                ),
                addVerticalSpacing(40),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

void _updateName(
  BuildContext context, {
  required AuthViewModel notifier,
  required String name,
}) async {
  await notifier.updateName(
    context,
    name: name,
  );
}
