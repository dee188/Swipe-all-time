import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/model/profile/pref_req.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/account_main/data/get_requests/models/preferences_settings_model.dart';
import 'package:swipe/modules/profile/views/widgets/preference_bottom_sheet_box.dart';

final settingsPreferenceProvider =
    StateNotifierProvider<PreferenceSettingsNotifier, PreferenceSettingsInfo>(
  (ref) => PreferenceSettingsNotifier(ref),
);

class PreferenceSettingsNotifier extends StateNotifier<PreferenceSettingsInfo> {
  PreferenceSettingsNotifier(this.ref) : super(PreferenceSettingsInfo()) {
    Future.microtask(_fetchPreferencesSettings);
  }
  final Ref ref;

  Future<void> _fetchPreferencesSettings() async {
    final notifier = ref.read(profileViewModelProvider.notifier);
    await notifier.fetchSettings();
  }

  Future<void> refreshSettings() => _fetchPreferencesSettings();

  List<String>? _asStringList(dynamic v) {
    if (v == null) return null;
    if (v is String) return [v];
    if (v is List) return v.map((e) => e.toString()).toList();
    return null;
  }

  List<int>? _asIntRange(dynamic v) {
    if (v is List && v.length >= 2) {
      final a = int.tryParse(v[0].toString());
      final b = int.tryParse(v[1].toString());
      if (a != null && b != null) return [a, b];
    }
    return null;
  }

  String? _asSingleString(dynamic v) {
    if (v == null) return null;
    if (v is String) return v;
    if (v is List && v.isNotEmpty) return v.first.toString();
    return v.toString();
  }

  void updatePreferences(Map<SpecialSetting, dynamic> payload) {
    final profileVm = ref.read(profileViewModelProvider.notifier);
    final current = state;

    var req = UserPreferenceRequestModel(
      userId: HiveStorage.userId,

      genderPreference: _asSingleString(current.genderPreference),

      religionPreference: current.religionPreference?.cast<String>(),
      ageRangePreference: current.ageRange?.cast<int>(),
      communicationStylePreference: current.communicationStyle?.cast<String>(),
      relationshipIntentPreference:
          current.relationshipTypePreference?.cast<String>(),

      drinkingPreference: current.drinking,
      smokingPreference: current.smoking,

      interestPreference: current.interests?.cast<String>(),

      ethnicityPreference: current.ethnicityPreference, // already List<String>

      maxDistancePreference: current.distance,

      // FIX: use activityLevel (string) as list, not hobbies
      fitnessLevelPreference: _asStringList(current.activityLevel),

      // Send height as strings like "5’09”"
      heightRangePreference: current.heightRange == null
          ? null
          : [
              _cmToFeetInchesString(current.heightRange![0]),
              _cmToFeetInchesString(current.heightRange![1]),
            ],

      politicalViewsPreference: current.politicalViews,

      importantValuesPreference: current.importantValues,
      dealBreakersPreference: current.dealBreakers,
    );

    for (final entry in payload.entries) {
      switch (entry.key) {
        case SpecialSetting.interestedIn:
          req = req.copyWith(
            genderPreference:
                _asSingleString(entry.value) ?? req.genderPreference,
          );
          break;

        case SpecialSetting.religionPreference:
          req = req.copyWith(
            religionPreference:
                _asStringList(entry.value) ?? req.religionPreference,
          );
          break;

        case SpecialSetting.preferredAge:
          req = req.copyWith(
            ageRangePreference:
                _asIntRange(entry.value) ?? req.ageRangePreference,
          );
          break;

        case SpecialSetting.communicationStyle:
          req = req.copyWith(
            communicationStylePreference:
                _asStringList(entry.value) ?? req.communicationStylePreference,
          );
          break;

        case SpecialSetting.familyType:
          req = req.copyWith(
            relationshipIntentPreference:
                _asStringList(entry.value) ?? req.relationshipIntentPreference,
          );
          break;

        case SpecialSetting.drinking:
          req = req.copyWith(
            drinkingPreference:
                _asSingleString(entry.value) ?? req.drinkingPreference,
          );
          break;

        case SpecialSetting.smoking:
          req = req.copyWith(
            smokingPreference:
                _asSingleString(entry.value) ?? req.smokingPreference,
          );
          break;

        case SpecialSetting.hobbies:
          req = req.copyWith(
            interestPreference:
                _asStringList(entry.value) ?? req.interestPreference,
          );
          break;

        case SpecialSetting.ethnicity:
          req = req.copyWith(
            ethnicityPreference:
                _asStringList(entry.value) ?? req.ethnicityPreference,
          );
          break;

        case SpecialSetting.maximumDistance:
          final dist = int.tryParse(entry.value.toString());
          req = req.copyWith(
            maxDistancePreference: dist ?? req.maxDistancePreference,
          );
          break;

        case SpecialSetting.activityLevel:
          req = req.copyWith(
            fitnessLevelPreference:
                _asStringList(entry.value) ?? req.fitnessLevelPreference,
          );
          break;

        case SpecialSetting.preferredHeight:
          if (entry.value is List && entry.value.length >= 2) {
            final a = double.tryParse(entry.value[0].toString());
            final b = double.tryParse(entry.value[1].toString());
            if (a != null && b != null) {
              req = req.copyWith(
                heightRangePreference: [
                  _cmToFeetInchesString(a),
                  _cmToFeetInchesString(b),
                ],
              );
            }
          }
          break;

        case SpecialSetting.politicalView:
          req = req.copyWith(
            politicalViewsPreference:
                _asSingleString(entry.value) ?? req.politicalViewsPreference,
          );
          break;

        case SpecialSetting.importantValues:
          req = req.copyWith(
            importantValuesPreference:
                _asStringList(entry.value) ?? req.importantValuesPreference,
          );
          break;

        case SpecialSetting.dealBreakers:
          req = req.copyWith(
            dealBreakersPreference:
                _asStringList(entry.value) ?? req.dealBreakersPreference,
          );
          break;

        case SpecialSetting.relationshipIntention:
          req = req.copyWith(
            relationshipIntentPreference:
                _asStringList(entry.value) ?? req.relationshipIntentPreference,
          );
          break;
        case SpecialSetting.loveLanguage:
          break;
      }
    }

    profileVm.patchPreferences(
      userPreferenceRequestModel: req,
    );
  }

  void updateSettings(Map<SpecialSetting, dynamic> payload) {
    final stringKeyedPayload = {
      for (var entry in payload.entries) entry.key.name: entry.value,
    };

    final notifier = ref.read(profileViewModelProvider.notifier);
    notifier.updateSettings(
      hideGoals: stringKeyedPayload['hideGoals'],
      pauseProfile: stringKeyedPayload['pauseProfile'],
      onlyVerifiedMatch: stringKeyedPayload['onlyVerifiedMatch'],
    );
  }
}

String _cmToFeetInchesString(num cmVal) {
  if (cmVal <= 0) return "";
  final totalInches = (cmVal.toDouble() / 2.54);
  final feet = totalInches ~/ 12;
  final inches = (totalInches - feet * 12).round();
  final inchesStr = inches.toString().padLeft(2, '0');
  return "$feet’$inchesStr”";
}
