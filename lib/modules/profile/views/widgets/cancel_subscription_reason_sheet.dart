import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../../../cores/constants/dummy_constants.dart';

class CancelSubscriptionBottomSheetBox extends ConsumerWidget {
  const CancelSubscriptionBottomSheetBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Expanded(
      child:
          Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        SingleChildScrollView(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                addVerticalSpacing(AppSpacing.medium),
                CustomText(
                  text: "Why are you cancelling your premium subscription?",
                  fontFamily: "Lato",
                  letterHeight: 1.1,
                  weight: FontWeight.w700,
                  letterSpacing: -.5,
                  isCenter: true,
                  size: 24,
                ),
                CustomRadioSelectorBuilder(
                  items: canselSubscriptionReasons,
                  activeItems: [],
                  // activeMembers: [accountInfoState.deleteAccountReason ?? ""],
                  onSelected: (reason) {
                    // ref
                    //     .read(
                    //   accountSettingsProvider.notifier,
                    // )
                    //     .updateAccountInfo(
                    //   {"deleteAccountReason": reason},
                    // );
                  },
                ),
              ]),
        ),
        Column(children: [
          SwipeButton(
            width: 200,
            text: "Proceed to cancel subscription",
            onClick: () {
              Get.back();
            },
          ),
          addVerticalSpacing(40),
        ])
      ]),
    );
  }
}
