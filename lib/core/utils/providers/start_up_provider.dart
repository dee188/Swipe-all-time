import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/onboarding_notification_update_provider.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/phone_verify.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';
import 'package:swipe/modules/chat/domain/chat_provider.dart';
import 'package:swipe/modules/events/data/event_provider.dart';
import 'package:swipe/modules/home/data/view_model/home_view_model.dart';
import 'package:swipe/modules/matches/view_model/match_view_model.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/account_main/data/get_requests/providers/settings_get_preference_provider.dart';

final isRestarting = StateProvider<bool>((_) => true);

final startupDataProvider = FutureProvider<void>(
  (ref) async {
    bool toRestart = ref.read(isRestarting);

    if (toRestart) {
      Future.microtask(
        () {
          ref.read(homeFeedProvider);
          ref.read(genChatProvider);
          ref.read(updateFCMTokenProvider);
          ref.read(profileViewModelProvider);
          ref.read(profileNotifierProvider);
          ref.read(serverEventsProvider);
          ref.read(settingsPreferenceProvider);
          ref.read(matchesViewModelProvider);
          // 7385178435
        },
      );
    } else {
      ref.read(phoneVerificationProvider.notifier).refreshProviders();

      Future.microtask(
        () {
          ref.read(isRestarting.notifier).state = true;
          //   ref.refresh(homeFeedProvider);
          //   ref.refresh(dashboardProvider);
          //   ref.refresh(updateFCMTokenProvider);
          //   ref.refresh(profileViewModelProvider);
          //   ref.refresh(likeProvider);
          //   ref.refresh(profileNotifierProvider);
          //   ref.refresh(serverEventsProvider);
          //   ref.refresh(notificationLogProvider);
          //   ref.refresh(notificationSettingsProvider);
          //   ref.refresh(settingsPreferenceProvider);
          //   // 7385178435
          //   ref.refresh(matchesProvider);
        },
      );
    }
  },
);
