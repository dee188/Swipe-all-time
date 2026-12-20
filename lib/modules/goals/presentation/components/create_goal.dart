import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/constants/dummy_constants.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/goals/data/state/goals_state.dart';
import 'package:swipe/modules/goals/domain/model/goals.dart';
import 'package:swipe/modules/goals/domain/model/single_goal_model.dart';
import 'package:swipe/modules/goals/domain/view_model/create_goal_validator.dart';
import 'package:swipe/modules/goals/domain/view_model/goals_provider.dart';
import 'package:swipe/modules/goals/presentation/components/goal_date_range.dart';
import 'package:swipe/modules/goals/presentation/widgets/goal_custom_dropdown.dart';

class CreateGoalView extends HookConsumerWidget {
  final String mode;
  final dynamic goal;

  const CreateGoalView({
    super.key,
    this.mode = "create",
    this.goal,
  });

  bool get isEditing => mode == "edit";

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalState = ref.watch(goalsProvider);
    final goalNotifier = ref.read(goalsProvider.notifier);
    final remainingChars = useState(200);

    /// ------------------------------------------
    /// NORMALIZE GOAL into _GoalPrefill
    /// ------------------------------------------
    late final _GoalPrefill? prefill = (() {
      if (goal == null) return null;

      if (goal is GoalsDocument) {
        return _GoalPrefill.fromGoalsDocument(goal);
      } else if (goal is SingleGoalData) {
        return _GoalPrefill.fromSingleGoalData(goal);
      }
      return null;
    })();

    /// ------------------------------------------
    /// CONTROLLERS INITIALIZATION
    /// ------------------------------------------
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final textCtrl = ref.read(textControllersProvider.notifier);

        textCtrl.initializeTextController([
          TextControllerStrings.goalTitle,
          TextControllerStrings.goalDescription,
          TextControllerStrings.reminderTime,
        ]);

        if (isEditing && prefill != null) {
          textCtrl.getTextController(TextControllerStrings.goalTitle).text =
              prefill.title;
          textCtrl
              .getTextController(TextControllerStrings.goalDescription)
              .text = prefill.description;

          textCtrl.getTextController(TextControllerStrings.reminderTime).text =
              prefill.reminderTime;

          remainingChars.value =
              200 - (prefill.description.length).clamp(0, 200);

          /// Sync into create-goal state
          goalNotifier.updateState({
            "selectedGoalType":
                prefill.type.isEmpty ? goalTypes.first : prefill.type,
            "startDate": prefill.startDate,
            "endDate": prefill.endDate,
            "setReminder": prefill.reminderEnabled,
            "timeHour": prefill.reminderTime.toUpperCase().contains("PM")
                ? TimeHour.pm
                : TimeHour.am,
            "frequency": prefill.frequency,
          });
        }
      });
      return null;
    }, []);

    final controllers = ref.watch(textControllersProvider);
    final ready = controllers.containsKey(TextControllerStrings.goalTitle) &&
        controllers.containsKey(TextControllerStrings.goalDescription) &&
        controllers.containsKey(TextControllerStrings.reminderTime);

    if (!ready) {
      return Scaffold(
        backgroundColor: context.backgroundColor,
        appBar: AppBar(title: const AppBarTitleText(label: "Goals")),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final titleCtrl =
        ref.read(textControllersProvider.notifier).getTextController(
              TextControllerStrings.goalTitle,
            );

    final descCtrl =
        ref.read(textControllersProvider.notifier).getTextController(
              TextControllerStrings.goalDescription,
            );

    final reminderCtrl =
        ref.read(textControllersProvider.notifier).getTextController(
              TextControllerStrings.reminderTime,
            );

    final canProceed = ref.watch(createGoalValidatorProvider);
    final isLoading = goalState.isCreating || goalState.isUpdating;

    return Scaffold(
      backgroundColor: context.backgroundColor,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: AppBarTitleText(
          label: mode == "edit" ? "Edit Goal" : "Create Goal",
        ),
        centerTitle: true,
      ),
      bottomNavigationBar: Container(
        color: context.backgroundColor,
        padding: const EdgeInsets.only(
          left: Constants.pageHorizontalPadding,
          right: Constants.pageHorizontalPadding,
          bottom: 20,
        ),
        child: SwipeButton(
          width: 200,
          text: mode == "edit" ? "Update Goal" : "Create Goal",
          loading: isLoading,
          onClick: canProceed
              ? () {
                  if (isEditing) {
                    goalNotifier.updateGoal(id: prefill?.id ?? "");
                  } else {
                    goalNotifier.createGoal();
                  }
                }
              : null,
        ),
      ),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: const EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              addVerticalSpacing(AppSpacing.medium),
              CustomLabelTextField(
                hintText: "Enter goal title",
                labelText: "Goal Title",
                boxHPadding: 8,
                radius: 10,
                textCtrl: titleCtrl,
                isRequired: true,
              ),
              addVerticalSpacing(AppSpacing.medium),
              CustomLabelTextField(
                boxHPadding: 8,
                hintText: "Enter goal description",
                labelText: "Description",
                radius: 10,
                noMaxLine: true,
                textInputForm: [LengthLimitingTextInputFormatter(200)],
                textCtrl: descCtrl,
                isRequired: true,
                onChange: (val) {
                  remainingChars.value = 200 - (val?.length ?? 0);
                },
              ),
              Align(
                alignment: Alignment.centerRight,
                child: CustomText(
                  text: "${remainingChars.value}",
                  color: remainingChars.value < 10
                      ? ThemeColors.redColor
                      : context.ashColor,
                ),
              ),
              addVerticalSpacing(AppSpacing.medium),

              /// ✅ Goal type dropdown now fully reactive
              CustomLabelDropDown(
                hintText: "Select type",
                items: goalTypes,
                radius: 10,
                selectedText: goalState.selectedGoalType,
                labelText: "Type of goals",
                onChange: (value) {
                  goalNotifier.updateState({"selectedGoalType": value});
                },
              ),
              addVerticalSpacing(AppSpacing.medium),

              GoalDateRange(
                startDate: goalState.startDate,
                endDate: goalState.endDate,
              ),
              addVerticalSpacing(AppSpacing.medium),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    text: "Reminder",
                    color: context.blackColor,
                    fontFamily: "Lato",
                    size: 16,
                  ),
                  CustomSwitch(
                    initialState: goalState.setReminder ?? false,
                    onChange: (isEnabled) {
                      log.d('THIS IS REMINDER 1 $isEnabled');
                      goalNotifier.updateState({
                        "setReminder": isEnabled,
                        "isReminderEnabled": isEnabled,
                        "timeHour": isEnabled ? TimeHour.am : null,
                      });
                    },
                  ),
                ],
              ),
              addVerticalSpacing(AppSpacing.medium),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                child: (goalState.setReminder ?? false)
                    ? Column(
                        key: const ValueKey('reminder-time-visible'),
                        children: [
                          CustomLabelTextField(
                            boxHPadding: 8,
                            hintText: "00:00",
                            labelText: "Reminder time",
                            radius: 10,
                            textCtrl: reminderCtrl,
                            textInputForm: [TimeTextInputFormatter()],
                            suffixIcon: AmPmSelector(
                              value: goalState.timeHour ?? TimeHour.am,
                              size: 36,
                              onChanged: (v) {
                                goalNotifier.updateState({"timeHour": v});
                                if (reminderCtrl.text.isNotEmpty) {
                                  reminderCtrl.text =
                                      reminderCtrl.text.replaceAll(
                                    RegExp(r'(AM|PM)', caseSensitive: false),
                                    v == TimeHour.am ? 'AM' : 'PM',
                                  );
                                } else {
                                  reminderCtrl.text =
                                      "08:00 ${v == TimeHour.am ? 'AM' : 'PM'}";
                                }
                              },
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(
                        key: ValueKey('reminder-time-hidden')),
              ),
              addVerticalSpacing(AppSpacing.medium),

              // Frequency
              _FrequencyRow(
                value: goalState.frequency ?? 0,
                onChanged: (v) {
                  goalNotifier.updateState({"frequency": v});
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AmPmSelector extends StatefulWidget {
  const AmPmSelector({
    super.key,
    this.value = TimeHour.am,
    this.onChanged,
    this.size = 40,
    this.spacing = 16,
    this.activeColor,
    this.inactiveColor,
    this.labelStyle,
  });

  final TimeHour value;
  final ValueChanged<TimeHour>? onChanged;
  final double size;
  final double spacing;
  final Color? activeColor;
  final Color? inactiveColor;
  final TextStyle? labelStyle;

  @override
  State<AmPmSelector> createState() => _AmPmSelectorState();
}

class _AmPmSelectorState extends State<AmPmSelector> {
  late TimeHour _selected = widget.value;

  void _select(TimeHour v) {
    if (_selected == v) return;
    setState(() => _selected = v);
    widget.onChanged?.call(v);
  }

  @override
  void didUpdateWidget(covariant AmPmSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _selected = widget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.activeColor ?? context.primaryColor;
    final inactive = widget.inactiveColor ?? context.blackColor;

    final selectedIcon = AppImage.radioCheckIcon;
    final unselectedIcon = AppImage.radioIcon;

    Widget buildPill(String label, TimeHour v) {
      final isSelected = _selected == v;
      return InkWell(
        onTap: () => _select(v),
        borderRadius: BorderRadius.circular(widget.size),
        child: Row(
          children: [
            SvgPicture.asset(
              isSelected ? selectedIcon : unselectedIcon,
              width: widget.size,
              height: widget.size,
            ),
            const SizedBox(width: 8),
            CustomText(
              text: label,
              color: isSelected ? active : inactive,
              weight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ],
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        buildPill('AM', TimeHour.am),
        SizedBox(width: widget.spacing),
        buildPill('PM', TimeHour.pm),
      ],
    );
  }
}

class _FrequencyRow extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  const _FrequencyRow({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const options = <int>[15, 30, 60];
    String labelFor(int v) => v == 60 ? "1 hour before" : "$v minutes before";

    return NewCustomLabelDropDown<int>(
      labelText: "Frequency",
      items: options,
      value: value,
      fillColor: Colors.transparent,
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
      labelBuilder: labelFor,
      hintText: "Select frequency",
    );
  }
}

/// ---------------------------------------------------------------------------
/// UNIFIED PREFILL MODEL  (Handles BOTH GoalsDocument + SingleGoalData)
/// ---------------------------------------------------------------------------
class _GoalPrefill {
  final String? id;
  final String title;
  final String description;
  final String type;
  final bool reminderEnabled;
  final String reminderTime;
  final DateTime? startDate;
  final DateTime? endDate;
  final int frequency;

  _GoalPrefill({
    this.id,
    this.title = "",
    this.description = "",
    this.type = "",
    this.reminderEnabled = false,
    this.reminderTime = "",
    this.startDate,
    this.endDate,
    this.frequency = 0,
  });

  factory _GoalPrefill.fromGoalsDocument(GoalsDocument g) => _GoalPrefill(
        id: g.id,
        title: g.title ?? "",
        description: g.description ?? "",
        type: g.type ?? "",
        reminderEnabled: g.isReminderEnabled ?? false,
        reminderTime: g.reminderTime ?? "",
        startDate: g.startDate,
        endDate: g.endDate,
        frequency: g.frequency ?? 0,
      );

  factory _GoalPrefill.fromSingleGoalData(SingleGoalData g) => _GoalPrefill(
        id: g.id,
        title: g.title ?? "",
        description: g.description ?? "",
        type: g.type ?? "",
        reminderEnabled: g.isReminderEnabled ?? false,
        reminderTime: g.reminderTime?.toString() ?? "",
        startDate: g.startDate,
        endDate: g.endDate,
        frequency: g.frequency ?? 0,
      );
}
