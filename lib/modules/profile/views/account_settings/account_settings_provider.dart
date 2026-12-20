import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/constants/constants.dart';
import 'package:swipe/core/utils/constants/string_constants.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/models/profile_details_model.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler_impl.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';
import 'package:swipe/modules/profile/data/state/account_info_state.dart';
import 'package:swipe/modules/profile/model/plans_model_res.dart';
import 'package:swipe/modules/profile/views/account_main/data/get_requests/models/preferences_settings_model.dart';
import 'package:swipe/modules/profile/views/account_main/data/get_requests/providers/settings_get_preference_provider.dart';
// ^ to read staged preferences for active values

final accountSettingsProvider =
    StateNotifierProvider<AccountSettingsNotifier, AccountInfoState>((ref) {
  final uiHandler = ref.read(authenticationUIHandlerProvider);
  return AccountSettingsNotifier(uiHandler);
});

class AccountSettingsNotifier extends StateNotifier<AccountInfoState> {
  final UIHandler uiHandler;
  AccountSettingsNotifier(this.uiHandler) : super(AccountInfoState());

  void updateSelectedPlan({PlansData? pickedPlan}) {
    if (pickedPlan != null) {
      state = state.copyWith(selectedPremiumPlan: pickedPlan);
    }
  }

  void updateAccountInfo(Map<String, dynamic> data) {
    log.d(":::The current dta is this ::: $data");

    state = state.copyWith(
      interestedIn: data["I’m interested in"],
      religion: data["Religion"],
      communicationStyle: data['Communication Style'],
      importantValues: data['Important values'],
      dealBreakers: data['Dealbreakers'],
      relationshipStatus: data["Relationship status"],
      paymentMethod: data["paymentMethod"],
      selectedPremiumPlan: data["pickedPlan"],
      relationType: data["Relationship type"],
      datingIntentions: data["Dating intentions"],
      politicalViews: data["Political/Ideological Views"],
      fitnessLevel: data["Fitness or activity level"],
      deleteAccountReason: data["deleteAccountReason"],
    );
  }

  void openThemeBottomSheet() {
    uiHandler.openThemeBottomSheet();
  }

  void openPreferenceSheet(
    String label, {
    required bool isProfile,
    Function(String savedValue)? onChange,
  }) {
    uiHandler.openPreferenceSheet(
      label,
      isProfile,
      onChange ??
          (String savedValue) {
            updateAccountInfo({
              label: savedValue,
            });
          },
    );
  }

  // Lists for the radio/selectors
  List<String> getMyList(String label) {
    log.d("::::The label is ::: $label");
    final field = AccountFieldX.fromLabel(label);
    switch (field) {
      case AccountField.interestedIn:
        return genderPreference;
      case AccountField.loveLanguage:
        return loveLanguage;
      case AccountField.religion:
        return religions;
      case AccountField.relationshipType:
        return familyType;
      case AccountField.relationshipStatus:
        return relationshipStatus;
      case AccountField.datingIntentions:
        return [...datingIntention];
      case AccountField.gender:
        return genderPreference;
      case AccountField.relationshipGoal:
        // If you need a list for this, plug it here; otherwise empty.
        return [];
      case null:
        return [];
    }
  }

// Active items should reflect staged prefs first, otherwise profile/account state
  List<String> getMyActiveList(String label) {
    final ref = Constants.genRef!;
    final profile = ref.read(profileNotifierProvider);
    final prefs = ref.read(settingsPreferenceProvider);

    final field = AccountFieldX.fromLabel(label);

    switch (field) {
      case AccountField.interestedIn:
        if ((prefs.genderPreference?.isNotEmpty ?? false)) {
          return [...prefs.genderPreference!];
        }
        if ((profile.genderPreference?.isNotEmpty ?? false)) {
          return [...profile.genderPreference!];
        }
        return [if (state.interestedIn != null) state.interestedIn!];

      case AccountField.religion:
        if ((profile.religionPreference?.isNotEmpty ?? false)) {
          return [...profile.religionPreference!];
        }
        if (state.religion != null) return [state.religion!];
        return [];

      case AccountField.relationshipGoal:
        return [profile.relationship ?? ""];

      case AccountField.datingIntentions:
        return [state.datingIntentions ?? ""];

      case AccountField.relationshipStatus:
        return [state.relationshipStatus ?? ""];

      case AccountField.loveLanguage:
      case AccountField.relationshipType:
      case AccountField.gender:
        // If you maintain staged copies of these in prefs/state, handle here.
        return [];

      case null:
        return [];
    }
  }

  void openDeleteAccountConfirmationSheet() {
    uiHandler.openDeleteAccountConfirmationSheet();
  }

  void openAccountDeletionEmailField() {
    uiHandler.goBack();
    uiHandler.openAccountDeletionEmailField();
  }

  void openLogoutDialog() {
    uiHandler.openLogoutDialog();
  }

  /// Fill text controllers & local AccountInfoState from fetched preference/profile info.
  void fillPreferences(
    PreferenceSettingsInfo preferenceSettings,
    ProfileDetailsInfo profileInfo,
  ) {
    final ref = Constants.genRef!;
    final controlNotifier = ref.read(textControllersProvider.notifier);

    // Map staged “interested in” and religion from PreferenceSettingsInfo correctly
    state = state.copyWith(
      // If you keep AccountInfoState.interestedIn as a String, pick first; UI shows staged list anyway
      interestedIn: (preferenceSettings.genderPreference?.isNotEmpty ?? false)
          ? preferenceSettings.genderPreference!.first
          : state.interestedIn,
      religion: (preferenceSettings.religionPreference?.isNotEmpty ?? false)
          ? preferenceSettings.religionPreference!.first
          : state.religion,
      relationshipStatus: profileInfo.relationshipStatus,
    );

    // Fill age range inputs
    final ageRange = preferenceSettings.ageRange;
    if (ageRange?.length == 2) {
      controlNotifier.getTextController(TextControllerStrings.minAge).text =
          ageRange!.first.toString();
      controlNotifier.getTextController(TextControllerStrings.maxAge).text =
          ageRange.last.toString();
    }
  }

  void openPremiumPaymentTypeSelectionSheet(
    Widget paymentInfo,
    double price,
    String currency,
    Function onPayment,
  ) {
    uiHandler.openPremiumPaymentTypeSelectionSheet(
      paymentInfo,
      price,
      currency,
      onPayment,
    );
  }
}

enum AccountField {
  interestedIn,
  loveLanguage,
  religion,
  relationshipType,
  relationshipStatus,
  datingIntentions,
  gender,
  relationshipGoal, // if you ever surface it as a field
}

extension AccountFieldX on AccountField {
  /// Canonical UI label for each field
  String get label {
    switch (this) {
      case AccountField.interestedIn:
        return "I’m interested in";
      case AccountField.loveLanguage:
        return "Love language";
      case AccountField.religion:
        return "Religion";
      case AccountField.relationshipType:
        return "Relationship type";
      case AccountField.relationshipStatus:
        return "Relationship status";
      case AccountField.datingIntentions:
        return "Dating intentions";
      case AccountField.gender:
        return "Gender";
      case AccountField.relationshipGoal:
        return "Relationship goal";
    }
  }

  /// Parse a label back into an enum (case/space sensitive to your UI text)
  static AccountField? fromLabel(String label) {
    for (final f in AccountField.values) {
      if (f.label == label.trim()) return f;
    }
    return null;
  }
}
