import 'package:swipe/modules/profile/model/plans_model_res.dart';

class AccountInfoState {
  final String? interestedIn;
  final String? basicInfo;
  final String? religion;
  final String? relationType;
  final String? relationshipStatus;
  final String? deleteAccountReason;
  final PlansData? selectedPremiumPlan;
  final String? paymentMethod;
  final String? datingIntentions;
  final String? fitnessLevel;
  final String? politicalViews;
  final String? communicationStyle;
  final String? dealBreakers;
  final String? importantValues;
  final String? ethnicity;
  final String? relationshipIntentions;
  final String? drinking;
  final String? smoking;

  AccountInfoState({
    this.interestedIn,
    this.basicInfo,
    this.religion,
    this.relationType,
    this.relationshipStatus,
    this.deleteAccountReason,
    this.selectedPremiumPlan,
    this.paymentMethod,
    this.datingIntentions,
    this.fitnessLevel,
    this.politicalViews,
    this.communicationStyle,
    this.dealBreakers,
    this.importantValues,
    this.ethnicity,
    this.relationshipIntentions,
    this.drinking,
    this.smoking,
  });

  AccountInfoState copyWith({
    String? interestedIn,
    String? basicInfo,
    String? religion,
    String? relationType,
    String? relationshipStatus,
    String? deleteAccountReason,
    PlansData? selectedPremiumPlan,
    String? paymentMethod,
    String? datingIntentions,
    String? fitnessLevel,
    String? politicalViews,
    String? communicationStyle,
    String? dealBreakers,
    String? importantValues,
    String? ethnicity,
    String? relationshipIntentions,
    String? drinking,
    String? smoking,
  }) {
    return AccountInfoState(
      interestedIn: interestedIn ?? this.interestedIn,
      basicInfo: basicInfo ?? this.basicInfo,
      religion: religion ?? this.religion,
      relationType: relationType ?? this.relationType,
      relationshipStatus: relationshipStatus ?? this.relationshipStatus,
      deleteAccountReason: deleteAccountReason ?? this.deleteAccountReason,
      selectedPremiumPlan: selectedPremiumPlan ?? this.selectedPremiumPlan,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      datingIntentions: datingIntentions ?? this.datingIntentions,
      fitnessLevel: fitnessLevel ?? this.fitnessLevel,
      politicalViews: politicalViews ?? this.politicalViews,
      communicationStyle: communicationStyle ?? this.communicationStyle,
      dealBreakers: dealBreakers ?? this.dealBreakers,
      importantValues: importantValues ?? this.importantValues,
      ethnicity: ethnicity ?? this.ethnicity,
      relationshipIntentions:
          relationshipIntentions ?? this.relationshipIntentions,
      drinking: drinking ?? this.drinking,
      smoking: smoking ?? this.smoking,
    );
  }
}
