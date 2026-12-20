import 'package:flutter/material.dart' show TextEditingController;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/goals/domain/model/goals.dart';

final createGoalValidatorProvider =
    StateNotifierProvider<CreateGoalController, bool>((ref) {
  final textControllersNotifier = ref.read(textControllersProvider.notifier);
  // final goalsState = ref.watch(goalsViewModelProvider);

  return CreateGoalController(
    ref,
    textControllersNotifier.getTextController(TextControllerStrings.goalTitle),
    textControllersNotifier
        .getTextController(TextControllerStrings.goalDescription),
    textControllersNotifier
        .getTextController(TextControllerStrings.reminderTime),
    draftGoal: GoalsDocument(),
  );
});

class CreateGoalController extends StateNotifier<bool> {
  final Ref ref;
  final TextEditingController goalTitleController;
  final TextEditingController goalDescriptionController;
  final TextEditingController reminderTimeController;

  GoalsDocument draftGoal;

  CreateGoalController(
    this.ref,
    this.goalTitleController,
    this.goalDescriptionController,
    this.reminderTimeController, {
    required this.draftGoal,
  }) : super(false) {
    // Attach listeners to input fields
    goalTitleController.addListener(_update);
    goalDescriptionController.addListener(_update);
    reminderTimeController.addListener(_update);

    // Optionally listen to other state providers if needed
    // ref.listen(...);

    _update(); // Initial validation
  }

  void _update() {
    final isValidTitle = goalTitleController.text.trim().isNotEmpty;
    final isValidDescription = goalDescriptionController.text.trim().isNotEmpty;
    final isValidType = (draftGoal.type ?? '').trim().isNotEmpty;

    final wantsReminder = draftGoal.isReminderEnabled ?? false;
    final isValidReminderTime =
        !wantsReminder || reminderTimeController.text.trim().isNotEmpty;
    final isValidReminderHour = !wantsReminder ||
        (draftGoal.reminderTime != null && draftGoal.reminderTime!.isNotEmpty);

    final isStartDateValid =
        draftGoal.startDate != null && draftGoal.startDate!.year > 1900;
    final isEndDateValid =
        draftGoal.endDate != null && draftGoal.endDate!.year > 1900;
    final isDateRangeValid = isStartDateValid && isEndDateValid;

    state = isValidTitle &&
        isValidDescription &&
        isValidType &&
        isValidReminderTime &&
        isValidReminderHour &&
        isDateRangeValid;
  }

  void updateDraftGoal(GoalsDocument updated) {
    draftGoal = updated;
    _update();
  }

  @override
  void dispose() {
    goalTitleController.removeListener(_update);
    goalDescriptionController.removeListener(_update);
    reminderTimeController.removeListener(_update);
    super.dispose();
  }
}
