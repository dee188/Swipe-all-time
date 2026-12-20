import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/route/deep_link_request_model.dart';
import 'package:swipe/config/route/deep_link_service.dart';
import 'package:swipe/core/alarm/alarm_provider.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/custom_dialog.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/goals/data/state/goals_state.dart';
import 'package:swipe/modules/goals/domain/model/goal_req_model.dart';
import 'package:swipe/modules/goals/domain/model/goals.dart';
import 'package:swipe/modules/goals/domain/model/single_goal_model.dart';
import 'package:swipe/modules/goals/domain/view_model/create_goal_validator.dart';
import 'package:swipe/modules/goals/domain/view_model/goal_view_model.dart';
import 'package:swipe/modules/goals/presentation/components/goal_delete_dialog_box.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

/// Provider the UI can consume. This notifier manages screen state (inputs, selections),
/// and delegates all network/storage work to GoalsViewModel.
final goalsProvider =
    StateNotifierProvider<GoalNotifier, GoalsViewState>((ref) {
  ref.keepAlive();
  return GoalNotifier(ref);
});

class GoalNotifier extends StateNotifier<GoalsViewState> {
  final Ref ref;
  GoalNotifier(this.ref) : super(const GoalsViewState()) {
    _getGoals();
  }

  void showActionDialog({
    required String title,
    required String message,
    required String buttonText,
    required VoidCallback onActionPressed,
  }) {
    HelperFunctions.openBottomSheetHandShake(
      title,
      message,
      buttonText: buttonText,
      onTapped: onActionPressed,
    );
  }

  // ---------- UI helpers ----------
  void initializeData() {
    final textRef = Constants.genRef!;
    state = state.copyWith(
      selectedGoalType: null,
      isReminderEnabled: false,
      setReminder: false, // ← keep UI switch in sync
      timeHour: null,
      startDate: DateTime(100),
      endDate: DateTime(100),
      activeGoal: null,
    );

    textRef.read(textControllersProvider.notifier).initializeTextController([
      TextControllerStrings.goalDescription,
      TextControllerStrings.goalTitle,
      TextControllerStrings.reminderTime,
    ]);
  }

  void updateState(Map<String, dynamic> data) {
    final updatedState = state.copyWith(
      selectedGoalType: data["selectedGoalType"] as String?,
      timeHour: data["timeHour"] is String
          ? (data["timeHour"] == "PM" ? TimeHour.pm : TimeHour.am)
          : data["timeHour"] as TimeHour?,
      isReminderEnabled: data["isReminderEnabled"] as bool?,
      setReminder: data["setReminder"] as bool?,
      startDate: data["startDate"] as DateTime?,
      endDate: data["endDate"] as DateTime?,
      frequency: data["frequency"] as int?,
    );

    state = updatedState;

    // ✅ Keep validator in sync with the latest selections and text fields
    final textNotifier = ref.read(textControllersProvider.notifier);
    final draftGoal = GoalsDocument(
      title:
          textNotifier.getTextController(TextControllerStrings.goalTitle).text,
      description: textNotifier
          .getTextController(TextControllerStrings.goalDescription)
          .text,
      reminderTime: textNotifier
          .getTextController(TextControllerStrings.reminderTime)
          .text,
      type: updatedState.selectedGoalType,
      startDate: updatedState.startDate,
      endDate: updatedState.endDate,
      isReminderEnabled: updatedState.isReminderEnabled,
    );

    ref.read(createGoalValidatorProvider.notifier).updateDraftGoal(draftGoal);
  }

  // ---------- Data fetch ----------
  Future<void> _getGoals() async {
    state = state.copyWith(isLoading: true);
    try {
      // ensure alarms are initialized
      ref.read(alarmProvider);

      await ref.read(goalsViewModelProvider.notifier).fetchGoals();
      final GoalsViewState vm = ref.read(goalsViewModelProvider);

      // Take documents from the single GoalModel and filter to future goals
      final List<GoalsDocument> all =
          (vm.goals?.documents ?? const <GoalsDocument>[])
              .where((doc) =>
                  (doc.endDate ?? DateTime.fromMillisecondsSinceEpoch(0))
                      .isAfter(DateTime.now()))
              .toList();

      state = state.copyWith(userGoals: all);
      await _runAlarmIntegration();
    } catch (e) {
      log.d("Error fetching goals: $e");
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void refreshGoals() {
    _getGoals();
  }

  // ---------- Create / Update / Delete ----------
  Future<bool> createGoal() async {
    try {
      if ((state.endDate ?? DateTime.now())
          .isBefore(state.startDate ?? DateTime.now())) {
        ToastNotification.showSimpleNotification(
          title: "End date cannot be earlier than start date",
        );
        return false;
      }

      final ctx = ref.read(globalBuildContextProvider)!;
      HelperFunctions.showPageLoader(ctx);

      final text = ref.read(textControllersProvider.notifier);
      final title =
          text.getTextController(TextControllerStrings.goalTitle).text.trim();
      final description = text
          .getTextController(TextControllerStrings.goalDescription)
          .text
          .trim();
      final reminderText = text
          .getTextController(TextControllerStrings.reminderTime)
          .text
          .trim();

      final reminderTime =
          _convertTo24HourFormat(state.timeHour?.name, reminderText);
      final req = GoalRequestModel(
        userId: HiveStorage.userId ?? "",
        title: title,
        description: description,
        type: state.selectedGoalType ?? '',
        startDate: state.startDate!,
        endDate: DateFormat("y-MM-dd")
            .parse(DateFormat("y-MM-dd").format(state.endDate!)),
        isReminderEnabled: state.isReminderEnabled ?? false,
        reminderTime: (reminderTime.isEmpty) ? "00:00" : reminderTime,
        frequency: state.frequency ?? 0,
      );

      await ref.read(goalsViewModelProvider.notifier).createGoal(req);
      final vm = ref.read(goalsViewModelProvider);
      showActionDialog(
        title: "Successfully created",
        message: "You have successfully added a new goal.",
        buttonText: "Back to goals",
        onActionPressed: () async {
          Get.close(3);
        },
      );
      if (vm.responseModel?.isSuccessful == true) {
        ToastNotification.showSimpleNotification(
            title: "Goal created successfully");
        refreshGoals();
        return true;
      } else {
        ToastNotification.showSimpleNotification(
          title: vm.responseModel?.message ?? "Operation failed, try again",
        );
      }
    } catch (e, s) {
      log.d(":::Error from goal creation :: $e\n$s");
    }
    return false;
  }

  Future<bool> updateGoal({String? id}) async {
    try {
      final ctx = ref.read(globalBuildContextProvider)!;
      final text = ref.read(textControllersProvider.notifier);

      final reminderText = text
          .getTextController(TextControllerStrings.reminderTime)
          .text
          .trim();
      final reminderTime =
          _convertTo24HourFormat(state.timeHour?.name, reminderText);

      final req = GoalRequestModel(
        userId: HiveStorage.userId ?? "",
        goalId: id ?? state.activeGoal?.id,
        title:
            text.getTextController(TextControllerStrings.goalTitle).text.trim(),
        description: text
            .getTextController(TextControllerStrings.goalDescription)
            .text
            .trim(),
        type: state.selectedGoalType,
        startDate: state.startDate!,
        endDate: DateFormat("y-MM-dd")
            .parse(DateFormat("y-MM-dd").format(state.endDate!)),
        isReminderEnabled: state.isReminderEnabled ?? false,
        reminderTime: reminderTime,
        frequency: state.frequency,
      );

      HelperFunctions.showPageLoader(ctx);
      await ref.read(goalsViewModelProvider.notifier).updateGoal(req);
      final vm = ref.read(goalsViewModelProvider);

      if (vm.responseModel?.isSuccessful == true) {
        showActionDialog(
          title: "Successfully updated",
          message: "You have successfully updated your goal.",
          buttonText: "Back to goals",
          onActionPressed: () async {
            Get.close(3);
          },
        );
        refreshGoals();
        return true;
      } else {
        Get.close(1);
        ToastNotification.showSimpleNotification(
          title: vm.responseModel?.message ?? "Operation failed, try again",
        );
      }
    } catch (e, s) {
      log.d(":::Error from goal update :: $e\n$s");
    }
    return false;
  }

  Future<bool> deleteGoal(String goalId) async {
    try {
      HelperFunctions.showPageLoader(ref.read(globalBuildContextProvider)!);
      await ref
          .read(goalsViewModelProvider.notifier)
          .deleteGoal({"goalId": goalId});
      final vm = ref.read(goalsViewModelProvider);

      if (vm.responseModel?.isSuccessful == true) {
        refreshGoals();
        ToastNotification.showSimpleNotification(
          title: "Goal deleted successfully",
        );
        Get.close(1);
        return true;
      } else {
        Get.close(1);
        ToastNotification.showSimpleNotification(
          title: vm.responseModel?.message ?? "Operation failed",
        );
      }
    } catch (e) {
      log.d(":::Error from goal delete :: $e ");
    }
    return false;
  }

  // ---------- Details / Join ----------
  Future<void> getSingleGoalDetails(String id) async {
    // Use read, not watch — safe for async
    final vmNotifier = ref.read(goalsViewModelProvider.notifier);

    // Fetch the goal safely
    await vmNotifier.fetchGoalById(goalId: id);

    // read again — never use watch here
    final vm = ref.read(goalsViewModelProvider);

    // Only update state if provider is still mounted
    if (!mounted) return;

    state = state.copyWith(singleGoal: vm.singleGoal);
  }

  Future<void> joinGoal(BuildContext context, String goalId) async {
    final profile = ref.watch(profileViewModelProvider).userProfileModel;
    final prof = ref.watch(profileViewModelProvider).profileDetails;
    final profileData = profile?.data?.first;
    if (profile == null) {
      ToastNotification.showSimpleNotification(
          title: "Unable to join: no profile found.");
      return;
    }

    try {
      final req = GoalRequestModel(
        goalId: goalId,
        userId: profileData?.id ?? '',
        fullName: prof?.fullName ?? '',
        profileImg:
            (prof?.images?.isNotEmpty ?? false) ? prof?.images!.first : null,
      );

      await ref.read(goalsViewModelProvider.notifier).joinGoal(req);
      final vm = ref.read(goalsViewModelProvider);

      if (vm.responseModel?.isSuccessful == true) {
        ToastNotification.showSimpleNotification(
            title: "Goal joined successfully.");
        // If you keep a joined list in UI, trigger fetch here if you add one in VM.
      } else {
        ToastNotification.showSimpleNotification(title: "Error joining goal.");
      }
    } catch (e) {
      ToastNotification.showSimpleNotification(title: "Error joining goal.");
      log.d(":::Error from join goal :: $e");
    }
  }

  // ---------- Navigation / dialogs ----------

  void openSingleEditScreen(SingleGoalModel goalInfo) {
    initializeData();

    final control = ref.read(textControllersProvider.notifier);
    TimeHour? hourValue;
    final goal = goalInfo.goal?.firstOrNull;
    String reminderTime = goal?.reminderTime ?? "";

    if (goal?.isReminderEnabled ?? false) {
      final time = (goal?.reminderTime ?? "00:00").split(":");
      final hour = int.tryParse(time.first) ?? 0;
      if (hour > 12) {
        hourValue = TimeHour.pm;
        final h = hour - 12;
        reminderTime = "${h.toString().padLeft(2, "0")}:${time.last}";
      } else {
        hourValue = TimeHour.am;
      }
    }

    control.getTextController(TextControllerStrings.goalTitle).text =
        goal?.title ?? "";
    control.getTextController(TextControllerStrings.reminderTime).text =
        reminderTime;
    control.getTextController(TextControllerStrings.goalDescription).text =
        goal?.description ?? "";

    state = state.copyWith(
      singleGoal: goalInfo,
      selectedGoalType: goal?.type,
      isReminderEnabled: goal?.isReminderEnabled ?? false,
      startDate: goal?.startDate,
      endDate: goal?.endDate,
      timeHour: hourValue,
    );

    Get.toNamed(Routes.editGoalScreen);
  }

  void openEditScreen(GoalsDocument goalInfo) {
    initializeData();

    final control = ref.read(textControllersProvider.notifier);
    TimeHour? hourValue;
    String reminderTime = goalInfo.reminderTime ?? "";

    if (goalInfo.isReminderEnabled ?? false) {
      final time = (goalInfo.reminderTime ?? "00:00").split(":");
      final hour = int.tryParse(time.first) ?? 0;
      if (hour > 12) {
        hourValue = TimeHour.pm;
        final h = hour - 12;
        reminderTime = "${h.toString().padLeft(2, "0")}:${time.last}";
      } else {
        hourValue = TimeHour.am;
      }
    }

    control.getTextController(TextControllerStrings.goalTitle).text =
        goalInfo.title ?? "";
    control.getTextController(TextControllerStrings.reminderTime).text =
        reminderTime;
    control.getTextController(TextControllerStrings.goalDescription).text =
        goalInfo.description ?? "";

    state = state.copyWith(
      activeGoal: goalInfo,
      selectedGoalType: goalInfo.type,
      isReminderEnabled: goalInfo.isReminderEnabled ?? false,
      startDate: goalInfo.startDate,
      endDate: goalInfo.endDate,
      timeHour: hourValue,
    );

    Get.toNamed(Routes.editGoalScreen);
  }

  void openDeleteDialog(BuildContext context, String goalId) {
    showCustomDialog(
      context,
      allowDismissal: false,
      child: GoalDeleteDialogBox(goalId: goalId),
    );
  }

  void shareMyGoal(BuildContext cxt, GoalsDocument goalInfo) {
    final DeepLinkRequestModel request = DeepLinkRequestModel(
      type: "GOAL",
      id: HelperFunctions.encodeString(goalInfo.id ?? ""),
      title: goalInfo.title ?? "",
      description: goalInfo.description ?? "",
    );

    DeepLinkingHandler.shareLink(cxt, request: request);
  }

  void shareSingleGoal(BuildContext cxt, SingleGoalModel goalInfo) {
    final goal = goalInfo.goal?.firstOrNull;
    final DeepLinkRequestModel request = DeepLinkRequestModel(
      type: "GOAL",
      id: HelperFunctions.encodeString(goal?.id ?? ""),
      title: goal?.title ?? "",
      description: goal?.description ?? "",
    );

    DeepLinkingHandler.shareLink(cxt, request: request);
  }

  // ---------- Reminders / alarms ----------
  Future<void> _runAlarmIntegration() async {
    final goals = state.userGoals ?? const <GoalsDocument>[];
    for (final g in goals) {
      if (g.isReminderEnabled ?? false) {
        await _updateAlarmSettings(g);
      }
    }
  }

  Future<void> _updateAlarmSettings(GoalsDocument goalInfo) async {
    final timeParts = (goalInfo.reminderTime ?? "00:00").split(":");
    final int hour = int.tryParse(timeParts[0]) ?? 0;
    final int minute = int.tryParse(timeParts[1]) ?? 0;

    final DateTime start = goalInfo.startDate ?? DateTime.now();
    final DateTime scheduleTime =
        start.add(Duration(hours: hour, minutes: minute));

    log.d(":::The goal date is :::: $scheduleTime");
    if (scheduleTime.isAfter(DateTime.now())) {
      await ref.read(alarmProvider.notifier).createAlarm(
            id: goalInfo.id.toString(),
            time: scheduleTime,
            title: goalInfo.title ?? "",
            description: goalInfo.description ?? "",
          );
    }
  }

  // ---------- utils ----------
  String _convertTo24HourFormat(String? timeHour, String time) {
    if (time.isEmpty) return time;
    final parts = time.split(":");
    int hour = int.tryParse(parts.first) ?? 0;
    final rest = parts.length > 1 ? parts.sublist(1).join(":") : "00";

    final suffix = timeHour?.toLowerCase();
    if (suffix == "pm" && hour < 12) hour += 12;
    if (suffix == "am" && hour == 12) hour = 0;

    // guard weird 24:xx input
    if (hour >= 24) return "23:59";
    return "${hour.toString().padLeft(2, '0')}:${rest.padLeft(2, '0')}";
  }
}
