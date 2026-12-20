import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/custom_text_button.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/core/widget/swipe_button.dart';

class ModernCalendar extends StatefulWidget {
  final ValueChanged<DateTime>? onDatePicked;
  final DateTime? initialDate;
  const ModernCalendar({super.key, this.onDatePicked, this.initialDate});

  @override
  State<ModernCalendar> createState() => _ModernCalendarState();
}

class _ModernCalendarState extends State<ModernCalendar> {
  late DateTime _focusedMonth;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    _focusedMonth = (_selectedDate ?? DateTime.now());
  }

  /* ─────────── header helpers ─────────── */

  /* ─────────── header helpers ─────────── */
  Future<void> _openMonthYearPicker() async {
    final now = DateTime.now();
    final firstYear = now.year - 65;
    final lastYear = now.year + 65;

    int yearIndex = _focusedMonth.year - firstYear; // 0-based
    int monthIndex = _focusedMonth.month - 1; // 0-based

    final bg = context.isDarkMode
        ? context.fieldColor.withValues(alpha: .6)
        : context.whiteColor;
    final selFill = const Color(0xFF4B164C);
    final selText = context.primaryColor;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: bg,
          title: CustomText(
            text: "Select month & year",
            fontFamily: "Lato",
            size: HelperFunctions.isTabletDevice(context) ? 14 : 16,
            color: context.isDarkMode ? context.whiteColor : context.blackColor,
          ),
          content: SizedBox(
            height: 200.w,
            child: Row(
              children: [
                /* ─ Year wheel ─ */
                Expanded(
                  child: ListWheelScrollView.useDelegate(
                    controller:
                        FixedExtentScrollController(initialItem: yearIndex),
                    itemExtent: 40,
                    physics: const FixedExtentScrollPhysics(),
                    onSelectedItemChanged: (i) => setLocal(() => yearIndex = i),
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: lastYear - firstYear + 1,
                      builder: (_, i) {
                        final isSel = i == yearIndex;
                        return Container(
                          decoration: BoxDecoration(
                            // color: isSel ? selFill : Colors.transparent,
                            border: Border.all(
                              color: isSel ? selFill : Colors.transparent,
                              width: 1.5.w,
                            ),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          alignment: Alignment.center,
                          child: CustomText(
                            text: '${firstYear + i}',
                            color: isSel
                                ? selText
                                : (context.isDarkMode
                                    ? context.primaryColor
                                    : context.blackColor),
                            weight: isSel ? FontWeight.w700 : FontWeight.w400,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                addHorizontalSpacing(10),
                /* ─ Month wheel ─ */
                Expanded(
                  child: ListWheelScrollView.useDelegate(
                    controller:
                        FixedExtentScrollController(initialItem: monthIndex),
                    itemExtent: 40,
                    physics: const FixedExtentScrollPhysics(),
                    onSelectedItemChanged: (i) =>
                        setLocal(() => monthIndex = i),
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: 12,
                      builder: (_, i) {
                        final isSel = i == monthIndex;
                        return Container(
                          decoration: BoxDecoration(
                            // color: isSel ? selFill : Colors.transparent,
                            border: Border.all(
                              color: isSel ? selFill : Colors.transparent,
                              width: 1.5.w,
                            ),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          alignment: Alignment.center,
                          child: CustomText(
                            text: DateFormat.MMMM().format(DateTime(0, i + 1)),
                            color: isSel
                                ? selText
                                : (context.isDarkMode
                                    ? context.primaryColor
                                    : context.blackColor),
                            weight: isSel ? FontWeight.w700 : FontWeight.w400,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: CustomTextButton(
                    text: "CANCEL",
                    textSize: 16.sp,
                    weight: FontWeight.w600,
                    color: context.primaryColor,
                    onClick: () => Navigator.pop(ctx),
                  ),
                ),
                addHorizontalSpacing(10),
                Expanded(
                  child: SwipeButton(
                    width: 1.sw * .1,
                    text: "OK",
                    color: context.primaryColor,
                    textColor: context.whiteColor,
                    onClick: () {
                      setState(() {
                        _focusedMonth = DateTime(
                          firstYear + yearIndex,
                          monthIndex + 1,
                        );
                      });
                      Navigator.pop(ctx);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /* ─────────── calendar logic ─────────── */

  List<String> get _weekdays => ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

  void _goToNextMonth() {
    final now = DateTime.now();
    final nextMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
    if (nextMonth.isAfter(DateTime(now.year, now.month))) return; // restrict
    setState(() {
      _focusedMonth = nextMonth;
    });
  }

  void _goToPreviousMonth() {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
    });
  }

  List<DateTime> _getDaysForMonth(DateTime month) {
    final first = DateTime(month.year, month.month, 1);
    final firstWeekday = first.weekday == 7 ? 0 : first.weekday;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final List<DateTime> days = [];

    for (int i = 0; i < firstWeekday - 1; i++) {
      days.add(first.subtract(Duration(days: firstWeekday - i - 1)));
    }
    for (int i = 0; i < daysInMonth; i++) {
      days.add(DateTime(month.year, month.month, i + 1));
    }
    while (days.length % 7 != 0) {
      days.add(days.last.add(const Duration(days: 1)));
    }
    return days;
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final days = _getDaysForMonth(_focusedMonth);

    const kFill = Color(0xFFD1A8EE);
    const kBorder = Color(0xFF4B164C);
    const kText = Colors.white;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Material(
        color: context.whiteColor,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /* ─── Header ─── */
            Padding(
              padding: EdgeInsets.all(12.sp),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: _openMonthYearPicker,
                    child: Row(
                      children: [
                        CustomText(
                          text: DateFormat.yMMMM().format(_focusedMonth),
                          fontFamily: "Lato",
                          size:
                              HelperFunctions.isTabletDevice(context) ? 12 : 14,
                          color: context.blackColor,
                          weight: FontWeight.w600,
                        ),
                        addHorizontalSpacing(5),
                        const Icon(Icons.keyboard_arrow_down_outlined),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                      Icons.chevron_left,
                      color: context.blackColor,
                    ),
                    onPressed: _goToPreviousMonth,
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.chevron_right,
                      color: context.blackColor,
                    ),
                    onPressed: _goToNextMonth,
                  ),
                ],
              ),
            ),

            /* ─── Weekday row ─── */
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _weekdays
                  .map(
                    (d) => Expanded(
                      child: Center(
                        child: CustomText(
                          text: d,
                          fontFamily: "Lato",
                          size:
                              HelperFunctions.isTabletDevice(context) ? 12 : 14,
                          color: context.blackColor,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            addVerticalSpacing(30),

            /* ─── Day grid ─── */
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: days.length,
              padding: EdgeInsets.all(8.sp),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (_, i) {
                final date = days[i];
                final isCurrentMonth = date.month == _focusedMonth.month;
                final today = DateTime.now();
                final bool isExplicit =
                    _selectedDate != null && _isSameDay(date, _selectedDate!);
                final bool isToday = _isSameDay(date, today);
                final bool highlight =
                    isExplicit || (_selectedDate == null && isToday);

                return GestureDetector(
                  onTap: () {
                    if (date.isAfter(DateTime.now())) {
                      return;
                    }
                    setState(() => _selectedDate = date);
                    widget.onDatePicked?.call(date);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: highlight
                          ? kFill
                          : !isCurrentMonth
                              ? const Color(0xFFF7F9FC)
                              : Colors.transparent,
                      border: Border.all(
                        color: highlight
                            ? kBorder
                            : isCurrentMonth
                                ? const Color(0xFFF0F2F5)
                                : Colors.transparent,
                        width: highlight ? 2.w : 1.5.w,
                      ),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Center(
                      child: CustomText(
                        text: '${date.day}',
                        size: HelperFunctions.isTabletDevice(context)
                            ? 12.sp
                            : 14.sp,
                        // color: highlight
                        color: date.isAfter(DateTime.now())
                            ? context.textGreyColor.withValues(alpha: 0.4)
                            : highlight
                                ? kText
                                : isCurrentMonth
                                    ? context.blackColor
                                    : context.textGreyColor,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
            addVerticalSpacing(20),
          ],
        ),
      ),
    );
  }
}
