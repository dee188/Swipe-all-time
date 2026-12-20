import 'package:swipe/cores/services/api_response.dart';
import 'package:swipe/modules/goals/domain/model/goals.dart';
import 'package:swipe/modules/goals/domain/model/single_goal_model.dart';

class GoalsViewState {
  // --- VM/network flags ---
  final bool isLoading;
  final bool isJoining;
  final bool isDeleting;
  final bool isUpdating;
  final bool isCreating;
  final bool isFetchingMembers;
  final bool isFetchGoalDetails;
  final bool haveFetchingError;
  final bool isFetchingSingleGoal;

  // --- VM/network data ---
  final String? errorMessage;
  final ApiResponse? responseModel;
  final GoalModel? goals;

  // --- UI/screen data ---
  final List<GoalsDocument>? userGoals;
  final GoalsDocument? activeGoal;
  final SingleGoalModel? singleGoal;

  final String? selectedGoalType;
  final TimeHour? timeHour;
  final int? frequency;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool? isReminderEnabled;
  final bool? setReminder;

  const GoalsViewState({
    this.isLoading = false,
    this.isJoining = false,
    this.isDeleting = false,
    this.isUpdating = false,
    this.isCreating = false,
    this.isFetchingMembers = false,
    this.isFetchGoalDetails = false,
    this.haveFetchingError = false,
    this.isFetchingSingleGoal = false,
    this.errorMessage,
    this.responseModel,
    this.goals,
    this.userGoals,
    this.activeGoal,
    this.singleGoal,
    this.selectedGoalType,
    this.timeHour,
    this.frequency,
    this.startDate,
    this.endDate,
    this.isReminderEnabled,
    this.setReminder,
  });

  GoalsViewState copyWith({
    bool? isLoading,
    bool? isJoining,
    bool? isDeleting,
    bool? isUpdating,
    bool? isCreating,
    bool? isFetchingMembers,
    bool? isFetchGoalDetails,
    bool? haveFetchingError,
    bool? isFetchingSingleGoal,
    String? errorMessage,
    ApiResponse? responseModel,
    GoalModel? goals,
    List<GoalsDocument>? userGoals,
    GoalsDocument? activeGoal,
    SingleGoalModel? singleGoal,
    String? selectedGoalType,
    TimeHour? timeHour, // ✅ enum
    int? frequency,
    DateTime? startDate,
    DateTime? endDate,
    bool? isReminderEnabled,
    bool? setReminder,
  }) {
    return GoalsViewState(
      isLoading: isLoading ?? this.isLoading,
      isJoining: isJoining ?? this.isJoining,
      isDeleting: isDeleting ?? this.isDeleting,
      isUpdating: isUpdating ?? this.isUpdating,
      isCreating: isCreating ?? this.isCreating,
      isFetchingMembers: isFetchingMembers ?? this.isFetchingMembers,
      isFetchGoalDetails: isFetchGoalDetails ?? this.isFetchGoalDetails,
      haveFetchingError: haveFetchingError ?? this.haveFetchingError,
      isFetchingSingleGoal: isFetchingSingleGoal ?? this.isFetchingSingleGoal,
      errorMessage: errorMessage ?? this.errorMessage,
      responseModel: responseModel ?? this.responseModel,
      goals: goals ?? this.goals,
      userGoals: userGoals ?? this.userGoals,
      activeGoal: activeGoal ?? this.activeGoal,
      singleGoal: singleGoal ?? this.singleGoal,
      selectedGoalType: selectedGoalType ?? this.selectedGoalType,
      timeHour: timeHour ?? this.timeHour, // ✅
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isReminderEnabled: isReminderEnabled ?? this.isReminderEnabled,
      setReminder: setReminder ?? this.setReminder,
    );
  }
}

enum TimeHour { am, pm }

extension TimeHourExtension on TimeHour {
  String get label => this == TimeHour.am ? "AM" : "PM";

  static TimeHour? fromString(String? value) {
    if (value == null) return null;
    return value.toUpperCase() == "AM" ? TimeHour.am : TimeHour.pm;
  }
}
