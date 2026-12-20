import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler_impl.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

class BioInputBottomSheetBox extends HookConsumerWidget {
  final Function(String) onSaved;
  const BioInputBottomSheetBox({
    super.key,
    required this.onSaved,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(profileNotifierProvider);
    final state = ref.watch(authViewModelProvider);
    // final profileState = ref.watch(profileViewModelProvider);
    final notifier = ref.read(authViewModelProvider.notifier);
    final isLoading = state.isUpdatingBio;
    final ValueNotifier<bool> canProceed = useState(false);
    final ValueNotifier<int> remainingChars = useState(200);
    // final bioData = profileState.userProfileModel?.data?.first.drinking ?? "";
    final bioTextCtrl = ref
        .watch(textControllersProvider.notifier)
        .getTextController(TextControllerStrings.bio);

    useEffect(() {
      Future.microtask(() {
        bioTextCtrl.text =
            ref.read(profileViewModelProvider).profileDetails?.bio ??
                userState.bio ??
                "";
      });
      return null;
    }, []);

    return GestureDetector(
      onTap: () {
        ref.read(authenticationUIHandlerProvider).hideKeyboard();
      },
      child: Container(
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            addVerticalSpacing(AppSpacing.small),
            CustomText(
              fontFamily: "Lato",
              text: "Add more details about yourself",
              size: HelperFunctions.isTabletDevice(context) ? 18 : 24,
              letterSpacing: -.5,
              weight: FontWeight.w500,
              color: context.textBlackColor,
            ),
            addVerticalSpacing(10),
            CustomText(
              text:
                  "People seeking a relationship appreciate seeing a bio that reflects your true self.",
              color: context.ashColor,
              size: HelperFunctions.isTabletDevice(context) ? 12 : 14,
              letterSpacing: -.4,
            ),
            addVerticalSpacing(AppSpacing.medium),
            CustomLabelTextField(
              hintText: "Tell us about yourself",
              noBorder: true,
              radius: 10,
              noMaxLine: true,
              minLines: 2,
              textInputForm: [LengthLimitingTextInputFormatter(200)],
              textCtrl: bioTextCtrl,
              onChange: (val) {
                canProceed.value = val?.trim().isNotEmpty ?? false;
                remainingChars.value = 200 - (val?.length ?? 0);
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: CustomText(
                text: "${remainingChars.value}",
                color: remainingChars.value < 10
                    ? ThemeColors.redColor
                    : context.ashColor,
                size: HelperFunctions.isTabletDevice(context) ? 10 : 14,
              ),
            ),
            addVerticalSpacing(AppSpacing.large),
            SwipeButton(
              width: 200,
              text: "Save",
              loading: isLoading,
              textColor: context.buttonTextColor,
              onClick: canProceed.value
                  ? () {
                      // ref.read(profileViewModelProvider.notifier).updateProfile({
                      //   "bio": bioTextCtrl.text.trim(),
                      // });
                      onSaved(bioTextCtrl.text);
                      _updateBio(
                        context,
                        notifier: notifier,
                        bio: bioTextCtrl.text,
                      );
                    }
                  : null,
            ),
            addVerticalSpacing(30),
          ],
        ),
      ),
    );
  }

  void _updateBio(
    BuildContext context, {
    required AuthViewModel notifier,
    required String bio,
  }) async {
    await notifier.updateBio(
      context,
      bio: bio,
    );
  }
}
