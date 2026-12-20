import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/events/data/model/event_calender_res.dart';

final selectedScheduleDate = StateProvider<DateTime>(
  (_) => DateTime.now(),
);

class CustomDatePickerScreen extends ConsumerStatefulWidget {
  final List<CalenderList> events;
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  const CustomDatePickerScreen({
    super.key,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.events,
  });

  @override
  ConsumerState createState() => _CustomDatePickerScreenState();
}

class _CustomDatePickerScreenState
    extends ConsumerState<CustomDatePickerScreen> {
  late DateTime currentDate;
  Set<String> eventsDays = {};

  @override
  void initState() {
    super.initState();
    currentDate = widget.initialDate;
    _processEvents();
    Future.microtask(() {
      ref.read(selectedScheduleDate.notifier).state = DateTime.now();
    });
  }

  List<DateTime> _getDaysForCalendar(DateTime date) {
    final firstDayOfMonth = DateTime(date.year, date.month, 1);
    final lastDayOfMonth = DateTime(date.year, date.month + 1, 0);
    final firstWeekday = firstDayOfMonth.weekday % 7; // Sunday = 0
    const totalDaysInGrid = 42;

    final leadingDays = List.generate(
      firstWeekday,
      (index) => firstDayOfMonth.subtract(Duration(days: firstWeekday - index)),
    );

    final daysInMonth = List.generate(
      lastDayOfMonth.day,
      (index) => DateTime(date.year, date.month, index + 1),
    );

    final trailingDays = List.generate(
      totalDaysInGrid - (leadingDays.length + daysInMonth.length),
      (index) => lastDayOfMonth.add(Duration(days: index + 1)),
    );

    return [...leadingDays, ...daysInMonth, ...trailingDays];
  }

  bool _isInRange(DateTime day) =>
      !(day.isBefore(widget.firstDate) || day.isAfter(widget.lastDate)) ||
      day.day == DateTime.now().day;

  void _processEvents() {
    eventsDays.clear();
    for (CalenderList event in widget.events) {
      eventsDays.add(DateFormat("y-MM-dd").format(event.eventDate!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final calendarDays = _getDaysForCalendar(currentDate);
    final String selectedDateFormatted =
        DateFormat("y-MM-dd").format(ref.watch(selectedScheduleDate));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        border: Border.all(width: 1.5, color: context.border2Color),
        color: context.whiteColor,
        borderRadius: BorderRadius.circular(10.96),
      ),
      child: Column(
        children: [
          _buildMonthSelector(),
          addVerticalSpacing(AppSpacing.large),
          _buildWeekdayRow(),
          addVerticalSpacing(AppSpacing.large),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: AppSpacing.small,
              crossAxisSpacing: AppSpacing.small,
            ),
            itemCount: calendarDays.length,
            itemBuilder: (context, index) =>
                _buildCalendarCell(calendarDays[index], selectedDateFormatted),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      PopupMenuButton(
        elevation: 4,
        splashRadius: 0,
        position: PopupMenuPosition.under,
        color: context.backgroundColor,
        shadowColor: context.borderColor.withValues(alpha: 0.3),
        itemBuilder: (context) => List.generate(12, (index) {
          final month = index + 1;
          return PopupMenuItem(
            value: month,
            child: CustomText(
              text: DateFormat("MMMM").format(DateTime(0, month)),
              size: 17.54,
              weight: FontWeight.w600,
              color: context.blackColor,
            ),
            onTap: () => setState(
                () => currentDate = DateTime(currentDate.year, month, 1)),
          );
        }),
        child: Row(children: [
          CustomText(
              text: DateFormat("MMMM y").format(currentDate),
              size: 17.54,
              weight: FontWeight.w600,
              color: context.blackColor),
          const Icon(Icons.keyboard_arrow_down_outlined, size: 24),
        ]),
      ),
      Row(children: [
        IconButton(
          icon: Icon(Icons.arrow_back_ios_new,
              size: 21.54, color: context.blackColor),
          onPressed: () => setState(() => currentDate =
              DateTime(currentDate.year, currentDate.month - 1, 1)),
        ),
        IconButton(
          icon: Icon(Icons.arrow_forward_ios,
              size: 21.54, color: context.blackColor),
          onPressed: () => setState(() => currentDate =
              DateTime(currentDate.year, currentDate.month + 1, 1)),
        ),
      ]),
    ]);
  }

  Widget _buildWeekdayRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
          .map(
            (day) => Expanded(
              child: CustomText(
                text: day,
                size: 13.15,
                isCenter: true,
                weight: FontWeight.w600,
                color: context.blackColor,
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildCalendarCell(DateTime day, String selectedDateFormatted) {
    final String dayFormatted = DateFormat("y-MM-dd").format(day);
    final bool isSelected = dayFormatted == selectedDateFormatted;
    final bool isDisabled = !_isInRange(day);
    final bool isFromOtherMonth =
        day.month != currentDate.month || day.year != currentDate.year;
    final bool hasEvent = eventsDays.contains(dayFormatted);

    return InkWell(
      onTap: isDisabled
          ? null
          : () => setState(
              () => ref.read(selectedScheduleDate.notifier).state = day),
      child: Stack(
        children: [
          Container(
            height: 41.72,
            width: 41.72,
            decoration: BoxDecoration(
              color: isSelected
                  ? context.secondaryColor
                  :
                  // context.isDarkMode
                  //         ? Colors.transparent
                  //         :
                  context.unSelectedDayColor,
              borderRadius: BorderRadius.circular(10.96),
            ),
            child: Center(
              child: CustomText(
                text: '${day.day}',
                size: 13.15,
                weight: isSelected ? FontWeight.w600 : null,
                color: isFromOtherMonth
                    ? context.textGreyColor.withValues(alpha: .5)
                    : null,
              ),
            ),
          ),
          if (hasEvent)
            Positioned(
              bottom: 2,
              left: 0,
              right: 0,
              child: CircleAvatar(
                radius: 3,
                backgroundColor: ThemeColors.greenColor,
              ),
            ),
        ],
      ),
    );
  }
}
