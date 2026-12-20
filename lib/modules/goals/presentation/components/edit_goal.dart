import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/constants/dummy_constants.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/goals/data/state/goals_state.dart';
import 'package:swipe/modules/goals/domain/view_model/create_goal_validator.dart';
import 'package:swipe/modules/goals/domain/view_model/goals_provider.dart';
import 'package:swipe/modules/goals/presentation/components/goal_date_range.dart';

class EditGoalView extends HookConsumerWidget {
  const EditGoalView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalState = ref.watch(goalsProvider);
    final goalNotifier = ref.read(goalsProvider.notifier);
    final canProceed = ref.watch(createGoalValidatorProvider);

    useEffect(() {
      Future.microtask(() {
        ref.read(globalBuildContextProvider.notifier).state = context;
      });
      return null;
    }, []);
    final TextControllersNotifier textControllersNotifier =
        ref.read(textControllersProvider.notifier);
    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        title: AppBarTitleText(
          label: "Edit Goal",
        ),
        centerTitle: true,
      ),
      bottomNavigationBar: Container(
        color: context.backgroundColor,
        padding: EdgeInsets.only(
          left: Constants.pageHorizontalPadding,
          right: Constants.pageHorizontalPadding,
          bottom: 20,
        ),
        child: SwipeButton(
          width: 200,
          text: "Update Goal",
          onClick: canProceed
              ? () {
                  goalNotifier.updateGoal();
                }
              : null,
        ),
      ),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: SingleChildScrollView(
          child: Column(children: [
            addVerticalSpacing(AppSpacing.medium),
            CustomLabelTextField(
              hintText: "Enter goal title",
              labelText: "Goal Title",
              textCtrl: textControllersNotifier
                  .getTextController(TextControllerStrings.goalTitle),
              isRequired: true,
            ),
            addVerticalSpacing(AppSpacing.medium),
            CustomLabelTextField(
              hintText: "Enter description",
              labelText: "Description",
              radius: 10,
              maxLines: 9,
              textCtrl: textControllersNotifier
                  .getTextController(TextControllerStrings.goalDescription),
              isRequired: true,
            ),
            addVerticalSpacing(AppSpacing.medium),
            CustomLabelDropDown(
              hintText: "Select type",
              items: goalTypes,
              selectedText: (goalState.selectedGoalType == null ||
                      goalState.selectedGoalType == "")
                  ? null
                  : goalState.selectedGoalType,
              labelText: "Type of goals",
              onChange: (value) {
                goalNotifier.updateState({"selectedGoalType": value});
              },
            ),
            addVerticalSpacing(AppSpacing.medium),
            GoalDateRange(),
            addVerticalSpacing(AppSpacing.medium),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              CustomText(
                text: "Reminder",
                color: context.blackColor,
                fontFamily: "Lato",
                size: 16,
              ),
              CustomSwitch(
                initialState: goalState.setReminder ?? false,
                onChange: (isEnabled) {
                  goalNotifier.updateState({
                    "setReminder": isEnabled,
                  });
                },
              ),
            ]),
            addVerticalSpacing(AppSpacing.medium),
            CustomLabelTextField(
              hintText: "00:00",
              labelText: "Reminder time",
              textCtrl: textControllersNotifier
                  .getTextController(TextControllerStrings.reminderTime),
              textInputForm: [
                TimeTextInputFormatter(),
              ],
              suffixIcon: Row(children: [
                ReminderItemBox(
                  label: "AM",
                  isSelected: goalState.timeHour == TimeHour.am,
                  onTapped: () {
                    goalNotifier.updateState({"timeHour": "AM"});
                  },
                ),
                addHorizontalSpacing(AppSpacing.medium),
                ReminderItemBox(
                    label: "PM",
                    isSelected: goalState.timeHour == TimeHour.pm,
                    onTapped: () {
                      goalNotifier.updateState({"timeHour": "PM"});
                    }),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class ReminderItemBox extends StatelessWidget {
  final String label;
  final Function()? onTapped;
  final bool isSelected;
  const ReminderItemBox({
    super.key,
    required this.label,
    this.onTapped,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconBuilder(
          iconPath: isSelected ? AppImage.radioCheckIcon : AppImage.radioIcon,
          onTapped: onTapped,
          noColor: true,
        ),
        SizedBox(width: 4.w),
        CustomText(
          text: label,
          color: context.blackColor,
        ),
      ],
    );
  }
}
