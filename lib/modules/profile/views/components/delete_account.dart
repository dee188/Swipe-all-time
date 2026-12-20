import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/local_data/text_controller_constants.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/utils/providers/context_contants.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../../../cores/constants/dummy_constants.dart';
import '../../../authentication/domain/view_model/notifier/text_controllers.dart';
import '../../data/state/account_info_state.dart';
import '../account_settings/account_settings_provider.dart';

class DeleteAccountView extends HookConsumerWidget {
  const DeleteAccountView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      Future.microtask(() {
        ref.read(globalBuildContextProvider.notifier).state = context;

        ref
            .read(
          accountSettingsProvider.notifier,
        )
            .updateAccountInfo({"deleteAccountReason": ""});
      });

      return null;
    }, []);
    final ValueNotifier<bool> canProceed = useState(false);
    final ValueNotifier<int> remainingChars = useState(100);

    AccountInfoState accountInfoState = ref.watch(accountSettingsProvider);
    final textCtrl = ref
        .read(textControllersProvider.notifier)
        .getTextController(TextControllerStrings.deleteOtherReason);

    textSub() {
      canProceed.value = textCtrl.text.isNotEmpty;
    }

    useEffect(() {
      textCtrl.addListener(textSub);

      return () => textCtrl.removeListener(textSub);
    }, []);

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
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          addVerticalSpacing(10),
          CustomText(
            text: "Delete account",
            fontFamily: "Lato",
            letterHeight: 1.1,
            weight: FontWeight.w700,
            letterSpacing: -1,
            size: HelperFunctions.getItemSize(
              38,
              13,
            ),
          ),
          addVerticalSpacing(10),
          SizedBox(
            width: 345.w,
            child: CustomText(
              text:
                  "Please select a reason why you want to delete your account.",
              fontFamily: "Lato",
              letterHeight: 1.3,
              letterSpacing: -0.4,
              color: context.textGreyColor,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(children: [
                CustomRadioSelectorBuilder(
                  items: deleteAccountReasons,
                  activeItems: [accountInfoState.deleteAccountReason ?? ""],
                  onSelected: (reason) {
                    ref
                        .read(
                      accountSettingsProvider.notifier,
                    )
                        .updateAccountInfo(
                      {"deleteAccountReason": reason},
                    );
                  },
                ),
                if (accountInfoState.deleteAccountReason == "Others") ...[
                  addVerticalSpacing(AppSpacing.medium),
                  CustomLabelTextField(
                    hintText: "Please specify the reason",
                    textCtrl: textCtrl,
                    noMaxLine: true,
                    radius: 8,
                    textInputForm: [LengthLimitingTextInputFormatter(100)],
                    onChange: (val) {
                      canProceed.value = val?.trim().isNotEmpty ?? false;
                      remainingChars.value = 100 - (val?.length ?? 0);
                    },
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: CustomText(
                      text: "${remainingChars.value}",
                      color: remainingChars.value < 10
                          ? ThemeColors.redColor
                          : context.ashColor,
                    ),
                  ),
                ]
              ]),
            ),
          ),
        ]),
      ),
      bottomNavigationBar: BottomAppBar(
        color: context.backgroundColor,
        elevation: 0,
        shadowColor: Colors.transparent,
        child: Column(children: [
          SwipeButton(
            width: 200,
            text: "Delete",
            textColor: context.buttonTextColor,
            textFontWeight: FontWeight.w600,
            onClick: accountInfoState.deleteAccountReason != null &&
                    (accountInfoState.deleteAccountReason != "Others" ||
                        (accountInfoState.deleteAccountReason == "Others" &&
                            canProceed.value))
                ? () {
                    ref
                        .read(accountSettingsProvider.notifier)
                        .openDeleteAccountConfirmationSheet();
                  }
                : null,
          ),
        ]),
      ),
    );
  }
}
