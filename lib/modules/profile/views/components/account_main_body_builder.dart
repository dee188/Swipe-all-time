import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';
import 'package:swipe/modules/profile/views/components/account_main_header.dart';

import 'account_premium_section_box.dart';
import 'account_safety_tab_box.dart';
import 'account_swipe_tab_box.dart';

class AccountMainBodyBuilder extends ConsumerWidget {
  const AccountMainBodyBuilder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileProvider = ref.watch(profileNotifierProvider);
    final activeTab = profileProvider.activeAccountTab ?? AccountTab.myAccount;

    switch (activeTab) {
      case AccountTab.myAccount:
        return const AccountSafetyTabBox();
      case AccountTab.plans:
        return const AccountPremiumSectionBox();
      case AccountTab.swipe:
        return const AccountSwipeTabBox();
    }
  }
}
