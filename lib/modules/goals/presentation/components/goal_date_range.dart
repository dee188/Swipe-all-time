import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/date_picker_box.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/goals/domain/view_model/goals_provider.dart';

class GoalDateRange extends HookConsumerWidget {
  final DateTime? startDate;
  final DateTime? endDate;

  const GoalDateRange({
    super.key,
    this.startDate,
    this.endDate,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.read(goalsProvider.notifier);

    final uiState = ref.watch(goalsProvider);
    final effectiveStart = startDate ?? uiState.startDate;
    final effectiveEnd = endDate ?? uiState.endDate;

    String formatDate(DateTime? date) =>
        date == null ? "dd/mm/yyyy" : DateFormat("dd/MM/y").format(date);

    final now = DateTime.now();
    final maxHorizon = DateTime(now.year + 2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Start Date
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: "Start date",
                    fontFamily: "Lato",
                    size: 16.sp,
                    color: context.blackColor,
                  ),
                  addVerticalSpacing(AppSpacing.small),
                  DatePickerBox(
                    label: formatDate(effectiveStart),
                    radius: 30.r,
                    minDate: now,
                    maxDate: effectiveEnd ?? maxHorizon,
                    onChanged: (picked) {
                      final updates = {
                        "startDate": picked,
                        "endDate": (effectiveEnd != null &&
                                effectiveEnd.isBefore(picked))
                            ? null
                            : effectiveEnd,
                      };
                      ui.updateState(updates);
                    },
                  ),
                ],
              ),
            ),
            addHorizontalSpacing(AppSpacing.medium),

            // End Date
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: "End date",
                    fontFamily: "Lato",
                    size: 16.sp,
                    color: context.blackColor,
                  ),
                  addVerticalSpacing(AppSpacing.small),
                  DatePickerBox(
                    label: formatDate(effectiveEnd),
                    radius: 30.r,
                    minDate: effectiveStart ?? now,
                    maxDate: maxHorizon,
                    onChanged: (picked) {
                      ui.updateState({"endDate": picked});
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
