import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/model/profile/pref_req.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/account_main/data/get_requests/providers/settings_get_preference_provider.dart';
import 'package:swipe/modules/profile/views/account_settings/account_settings_provider.dart';

import 'account_settings_widget_exporter.dart';

class PreferenceBottomSheetBox extends ConsumerWidget {
  final String label;
  final bool isProfile;
  final Function(String) onChange;

  const PreferenceBottomSheetBox({
    super.key,
    required this.label,
    required this.onChange,
    required this.isProfile,
  });

  static const List<SpecialSetting> specialSettings = [
    SpecialSetting.preferredHeight,
    SpecialSetting.preferredAge,
    SpecialSetting.maximumDistance,
    SpecialSetting.ethnicity,
    SpecialSetting.interestedIn,
    SpecialSetting.religionPreference,
    SpecialSetting.familyType,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authViewModelProvider);
    final profileState = ref.watch(profileViewModelProvider);
    final specialSetting = specialSettingFromLabel(label);
    final notifier = ref.read(accountSettingsProvider.notifier);

    final isLoading = state.isUpdatingBio ||
        state.isUpdatingEthnicity ||
        profileState.isPatchingProfile ||
        profileState.isUpdatingSettings ||
        profileState.isPatchingPreferences;

    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 1.w).copyWith(bottom: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              addVerticalSpacing(10),
              Align(
                alignment: Alignment.centerLeft,
                child: CustomText(
                  text: label,
                  size: 20.sp,
                  fontFamily: "Lato",
                  weight: FontWeight.w500,
                ),
              ),
              if (specialSetting != null)
                _buildSpecialInput(specialSetting)
              else
                CustomRadioSelectorBuilder(
                  items: notifier.getMyList(label),
                  activeItems: notifier.getMyActiveList(label),
                  onSelected: onChange,
                ),
              // addVerticalSpacing(10),
              Align(
                alignment: Alignment.topCenter,
                child: SafeArea(
                  bottom: false,
                  child: SwipeButton(
                    width: 1.sw,
                    text: "Save",
                    loading: isLoading,
                    onClick: () async {
                      await _handleSave(ref, specialSetting, context);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSpecialInput(SpecialSetting setting) {
    switch (setting) {
      case SpecialSetting.preferredHeight:
        return BuildEthnicityHeightPickerRow();
      case SpecialSetting.preferredAge:
        return BuildEthnicityAgePickerRow();
      case SpecialSetting.maximumDistance:
        return BuildEthnicityDistanceSettings(onChange: (name, value) {});
      case SpecialSetting.ethnicity:
        return BuildEthnicitySelector();
      case SpecialSetting.interestedIn:
        return BuildGenderPicker();
      case SpecialSetting.religionPreference:
        return BuildReligionPreferencePicker();
      case SpecialSetting.relationshipIntention:
        return RelationshipIntentionsSelector();
      case SpecialSetting.familyType:
        return RelationshipTypeSelector();
      case SpecialSetting.drinking:
        return DrinkingPreferenceSelector();
      case SpecialSetting.smoking:
        return SmokingPreferenceSelector();
      case SpecialSetting.activityLevel:
        return ActivityLevelSelector();
      case SpecialSetting.politicalView:
        return PoliticalViewSelector();
      case SpecialSetting.importantValues:
        return ImportantValuesSelector();
      case SpecialSetting.dealBreakers:
        return DealbreakersSelector();
      case SpecialSetting.communicationStyle:
        return CommunicationStyleSelector();
      case SpecialSetting.hobbies:
        return HobbiesAndInterestsSelector();
      case SpecialSetting.loveLanguage:
        return const SizedBox.shrink();
    }
  }

  Future<void> _handleSave(
    WidgetRef ref,
    SpecialSetting? setting,
    BuildContext context,
  ) async {
    final textCtrl = ref.read(textControllersProvider.notifier);
    final profile = ref.watch(profileNotifierProvider);
    final profileVM = ref.read(profileViewModelProvider.notifier);
    final prefsVM = ref.read(settingsPreferenceProvider.notifier);

    // ADD: read the staged preferences
    final preferenceInfo = ref.watch(settingsPreferenceProvider);

    void showError(String msg) =>
        ToastNotification.showSimpleNotification(title: msg);

    // -------- PROFILE PATCH BRANCH --------
    if (isProfile == true) {
      log.d('NA HERE I Enter');

      if (setting == SpecialSetting.interestedIn) {
        log.d('NA HERE I DEY');
        // Use the staged value from settingsPreferenceProvider
        String? asSingleString(dynamic v) {
          if (v == null) return null;
          if (v is String) return v;
          if (v is List && v.isNotEmpty) return v.first.toString();
          return v.toString();
        }

        final req = UserPreferenceRequestModel(
          userId: HiveStorage.userId,
          genderPreference: asSingleString(preferenceInfo.genderPreference),
        );

        await profileVM.patchPreferences(
          userPreferenceRequestModel: req,
        );
        return;
      }

      final Map<String, dynamic> body = {
        "userId": HiveStorage.userId,
        if (setting == SpecialSetting.drinking)
          "drinking": profile.alcohol ?? "",
        if (setting == SpecialSetting.smoking) "smoking": profile.smoke ?? "",
        if (setting == SpecialSetting.relationshipIntention)
          "relationshipIntention": profile.relationshipStatus ?? "",
        if (setting == SpecialSetting.activityLevel)
          "fitnessLevel": profile.activityLevel ?? "",
        if (setting == SpecialSetting.politicalView)
          "politicalViews": profile.politicalView ?? "",
        if (setting == SpecialSetting.religionPreference)
          "religion": profile.religion ?? "",
        if (setting == SpecialSetting.importantValues)
          "importantValues": profile.importantValues ?? [],
        if (setting == SpecialSetting.dealBreakers)
          "dealBreakers": profile.dealBreakers ?? [],
        if (setting == SpecialSetting.communicationStyle)
          "communicationStyle": profile.communicationStyle ?? [],
        if (setting == SpecialSetting.hobbies)
          "interests": profile.interests ?? [],
      };

      body.removeWhere((k, v) {
        if (v == null) return true;
        if (v is String && v.trim().isEmpty) return true;
        if (v is List && v.isEmpty) return true;
        return false;
      });

      if (body.isEmpty) {
        showError("Nothing to update");
        return;
      }

      await profileVM.patchProfile(
        context,
        body: body,
        toGoBack: true,
      );
      return;
    }

    // -------- PREFERENCES BRANCH --------
    if (setting == SpecialSetting.maximumDistance) {
      final distText =
          textCtrl.getTextController(TextControllerStrings.maxDistance).text;
      final dist = int.tryParse(distText);
      if (dist == null || dist <= 0) {
        showError("Invalid distance.");
        return;
      }
      prefsVM.updatePreferences({SpecialSetting.maximumDistance: dist});
      return;
    }

    if (setting == SpecialSetting.preferredAge) {
      final minAge =
          textCtrl.getTextController(TextControllerStrings.minAge).text;
      final maxAge =
          textCtrl.getTextController(TextControllerStrings.maxAge).text;

      final min = int.tryParse(minAge);
      final max = int.tryParse(maxAge);
      if (min == null || max == null || min < 18 || max < min) {
        showError("Invalid age range.");
        return;
      }
      prefsVM.updatePreferences({
        SpecialSetting.preferredAge: [min, max]
      });
      return;
    }

    if (setting == SpecialSetting.preferredHeight) {
      final minH =
          textCtrl.getTextController(TextControllerStrings.minHeight).text;
      final maxH =
          textCtrl.getTextController(TextControllerStrings.maxHeight).text;

      final minCm = heightStrToCm(minH);
      final maxCm = heightStrToCm(maxH);

      if (minCm <= 0 || maxCm <= 0 || maxCm < minCm) {
        showError("Invalid height range");
        return;
      }
      prefsVM.updatePreferences({
        SpecialSetting.preferredHeight: [minCm, maxCm]
      });
      return;
    }

    if (setting == SpecialSetting.interestedIn) {
      // Optional: also use staged value when not in profile patch branch
      prefsVM.updatePreferences({
        SpecialSetting.interestedIn:
            (preferenceInfo.genderPreference?.isNotEmpty ?? false)
                ? preferenceInfo.genderPreference!.first
                : (profile.genderPreference?.firstOrNull ?? ''),
      });
      return;
    }

    if (setting == SpecialSetting.religionPreference) {
      prefsVM.updatePreferences({
        SpecialSetting.religionPreference: profile.religionPreference ?? [],
      });
      return;
    }

    if (setting == SpecialSetting.familyType) {
      prefsVM.updatePreferences({
        SpecialSetting.familyType: profile.relationshipTypePreference ?? [],
      });
      return;
    }

    if (setting == SpecialSetting.drinking) {
      prefsVM.updatePreferences({
        SpecialSetting.drinking: profile.alcohol ?? '',
      });
      return;
    }

    if (setting == SpecialSetting.smoking) {
      prefsVM.updatePreferences({
        SpecialSetting.smoking: profile.smoke ?? '',
      });
      return;
    }

    if (setting == SpecialSetting.hobbies) {
      prefsVM.updatePreferences({
        SpecialSetting.hobbies: profile.interests ?? [],
      });
      return;
    }

    if (setting == SpecialSetting.relationshipIntention) {
      prefsVM.updatePreferences({
        SpecialSetting.relationshipIntention: profile.relationshipStatus ?? '',
      });
      return;
    }

    if (setting == SpecialSetting.loveLanguage) {
      prefsVM.updatePreferences({
        SpecialSetting.loveLanguage: profile.loveLanguages ?? [],
      });
      return;
    }

    if (setting == SpecialSetting.activityLevel) {
      prefsVM.updatePreferences({
        SpecialSetting.activityLevel: profile.activityLevel ?? [],
      });
      return;
    }
    if (setting == SpecialSetting.communicationStyle) {
      prefsVM.updatePreferences({
        SpecialSetting.communicationStyle: profile.communicationStyle ?? [],
      });
      return;
    }
  }

  // unchanged helper
  double heightStrToCm(String input) {
    if (input.trim().isEmpty) return 0.0;

    String s = input.trim().toLowerCase();
    s = s
        .replaceAll('’', "'")
        .replaceAll('′', "'")
        .replaceAll('“', '"')
        .replaceAll('”', '"')
        .replaceAll('″', '"');

    if (s.contains('-')) {
      s = s.split('-').first.trim();
    } else if (s.contains('to')) {
      s = s.split('to').first.trim();
    }

    double? parseNum(String v) {
      final norm = v.replaceAll(',', '.').trim();
      return double.tryParse(norm);
    }

    if (s.contains("cm")) {
      final numStr = s.replaceAll("cm", "").trim();
      final val = parseNum(numStr);
      if (val != null && val > 0) return val;
    }

    if (s.contains("m") && !s.contains("cm")) {
      final numStr = s.replaceAll("m", "").trim();
      final val = parseNum(numStr);
      if (val != null && val > 0) return val * 100.0;
    }

    if (s.contains("ft") || s.contains("'")) {
      int feet = 0;
      int inches = 0;

      if (s.contains("ft")) {
        final parts = s.split("ft");
        feet = int.tryParse(parts.first.trim()) ?? 0;
        if (parts.length > 1) {
          final inchStr = parts.last
              .replaceAll("in", "")
              .replaceAll("\"", "")
              .replaceAll("inches", "")
              .trim();
          inches = int.tryParse(inchStr) ?? 0;
        }
      } else if (s.contains("'")) {
        final parts = s.split("'");
        feet = int.tryParse(parts.first.trim()) ?? 0;
        if (parts.length > 1) {
          final inchStr = parts.last
              .replaceAll("\"", "")
              .replaceAll("in", "")
              .replaceAll("inches", "")
              .trim();
          inches = int.tryParse(inchStr) ?? 0;
        }
      }

      final totalInches = feet * 12 + inches;
      if (totalInches > 0) return totalInches * 2.54;
    }

    if (s.contains("in") || s.contains("\"")) {
      final numStr = s.replaceAll("in", "").replaceAll("\"", "").trim();
      final val = parseNum(numStr);
      if (val != null && val > 0) return val * 2.54;
    }

    if (s.contains("ft")) {
      final numStr = s.replaceAll("ft", "").trim();
      final val = parseNum(numStr);
      if (val != null && val > 0) return val * 30.48;
    }

    final val = parseNum(s);
    if (val != null && val > 0) {
      if (val < 3.0) return val * 100.0; // meters
      if (val >= 20 && val <= 100) return val * 2.54; // inches
      if (val >= 100 && val <= 300) return val; // centimeters
    }

    return 0.0;
  }
}

enum SpecialSetting {
  preferredHeight,
  preferredAge,
  maximumDistance,
  ethnicity,
  interestedIn,
  religionPreference,
  relationshipIntention,
  familyType,
  smoking,
  drinking,
  activityLevel,
  politicalView,
  importantValues,
  dealBreakers,
  communicationStyle,
  hobbies,
  loveLanguage,
}

extension SpecialSettingExtension on SpecialSetting {
  String get label {
    switch (this) {
      case SpecialSetting.preferredHeight:
        return "Preferred height";
      case SpecialSetting.preferredAge:
        return "Preferred age";
      case SpecialSetting.maximumDistance:
        return "Maximum Distance";
      case SpecialSetting.ethnicity:
        return "Ethnicity";
      case SpecialSetting.interestedIn:
        return "I'm interested in";
      case SpecialSetting.religionPreference:
        return "Religion Preference";
      case SpecialSetting.relationshipIntention:
        return "Relationship Intentions";
      case SpecialSetting.familyType:
        return "Relationship Type";
      case SpecialSetting.drinking:
        return "Drinking";
      case SpecialSetting.smoking:
        return "Smoking";
      case SpecialSetting.activityLevel:
        return "Fitness or activity level";
      case SpecialSetting.politicalView:
        return "Political/Ideological Views";
      case SpecialSetting.importantValues:
        return "Important values";
      case SpecialSetting.dealBreakers:
        return "Dealbreakers";
      case SpecialSetting.communicationStyle:
        return "Communication Style";
      case SpecialSetting.hobbies:
        return "Interests";
      case SpecialSetting.loveLanguage:
        return "Love Language";
    }
  }
}

SpecialSetting? specialSettingFromLabel(String label) {
  return SpecialSetting.values.firstWhereOrNull(
    (e) => e.label.toLowerCase() == label.toLowerCase(),
  );
}
