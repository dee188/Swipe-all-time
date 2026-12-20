import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/events/data/event_provider.dart';

class FilterDateSettings extends StatelessWidget {
  final DateTime? initialStart;
  final DateTime? initialEnd;
  final void Function(DateTime?, DateTime?) onDatePicked;

  const FilterDateSettings({
    super.key,
    this.initialStart,
    this.initialEnd,
    required this.onDatePicked,
  });

  String formatDate(DateTime? date) {
    if (date == null) return "Select date";
    return DateFormat("dd/MM/yyyy").format(date);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final maxHorizon = DateTime(now.year + 2);
    final effectiveStart = initialStart;
    final effectiveEnd = initialEnd;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: "Date Range",
          fontFamily: "Lato",
          size: 16.sp,
          color: context.blackColor,
          weight: FontWeight.w600,
        ),
        addVerticalSpacing(AppSpacing.small),

        /// Start & End Date Row
        Row(
          children: [
            // Start Date Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: "From",
                    fontFamily: "Lato",
                    size: 14.sp,
                    weight: FontWeight.w400,
                    color: context.ashColor,
                  ),
                  addVerticalSpacing(AppSpacing.xSmall),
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
                      onDatePicked(updates["startDate"], updates["endDate"]);
                    },
                  ),
                ],
              ),
            ),
            addHorizontalSpacing(AppSpacing.medium),

            // End Date Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: "To",
                    fontFamily: "Lato",
                    size: 14.sp,
                    weight: FontWeight.w400,
                    color: context.ashColor,
                  ),
                  addVerticalSpacing(AppSpacing.xSmall),
                  DatePickerBox(
                    label: formatDate(effectiveEnd),
                    radius: 30.r,
                    minDate: effectiveStart ?? now,
                    maxDate: maxHorizon,
                    onChanged: (picked) {
                      onDatePicked(effectiveStart, picked);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),

        addVerticalSpacing(AppSpacing.medium),

        /// Quick Date Shortcuts
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: _QuickDateButton("Today", () {
                final today = DateTime.now();
                onDatePicked(today, today);
              }),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: _QuickDateButton("This Week", () {
                final now = DateTime.now();
                final startWeek = now;
                final endWeek = now.add(const Duration(days: 7));
                onDatePicked(startWeek, endWeek);
              }),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: _QuickDateButton("This Month", () {
                final now = DateTime.now();
                final startMonth = DateTime(now.year, now.month, 1);
                final endMonth =
                    DateTime(now.year, now.month + 1, 0); // Last day of month
                onDatePicked(startMonth, endMonth);
              }),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickDateButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _QuickDateButton(this.text, this.onTap);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 20.w,
          vertical: 10.h,
        ),
        decoration: BoxDecoration(
          border: Border.all(
            width: .5.w,
            color: context.ashColor.withValues(
              alpha: .3,
            ),
          ),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Center(
          child: CustomText(
            text: text,
            fontFamily: "Lato",
            size: 12.sp,
            color: context.ashColor,
          ),
        ),
      ),
    );
  }
}

class FilterDistanceSettings extends HookConsumerWidget {
  final double? initialValue;
  final ValueChanged<double>? onChanged;

  const FilterDistanceSettings({
    super.key,
    this.initialValue,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventState = ref.watch(serverEventsProvider);
    final notifier = ref.read(serverEventsProvider.notifier);

    final distance = useState<double>(
      initialValue ?? eventState.selectedDistance ?? 10,
    );

    log.d("Current distance filter: ${distance.value}");

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: "Distance",
          fontFamily: "Lato",
          size: 16.sp,
          weight: FontWeight.w600,
          color: context.blackColor,
        ),
        addVerticalSpacing(AppSpacing.small),
        Container(
          width: double.infinity,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          decoration: BoxDecoration(
            color: context.whiteColor,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: "0 Km",
                    fontFamily: "Lato",
                    size: 12.sp,
                    weight: FontWeight.w400,
                    color: context.ashColor,
                  ),
                  CustomText(
                    text: "100 Km",
                    fontFamily: "Lato",
                    size: 12.sp,
                    weight: FontWeight.w400,
                    color: context.ashColor,
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Slider(
                value: distance.value,
                max: 100,
                min: 1,
                padding: EdgeInsets.zero,
                onChanged: (value) {
                  distance.value = value;

                  if (onChanged != null) onChanged!(value);

                  notifier.updateFilterParams({"distance": value});
                },
                inactiveColor: HexColor("#6D53F4").withValues(alpha: .2),
                activeColor: context.primaryColor,
              ),
              SizedBox(height: 10.h),
              CustomText(
                text: "At ${distance.value.toStringAsFixed(1)} Km",
                fontFamily: "Lato",
                size: 12.sp,
                weight: FontWeight.w600,
                color: context.ashColor,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class FilterDatePickerBox extends StatelessWidget {
  final String label;
  final String value;
  const FilterDatePickerBox({
    super.key,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      width: double.infinity,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(width: 1, color: context.greyColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomText(
            text: value,
            size: 16,
            color:
                value != label ? context.textBlackColor : context.textGreyColor,
            fontFamily: "Lato",
          ),
          IconBuilder(iconPath: AppImage.calendarIcon),
        ],
      ),
    );
  }
}
