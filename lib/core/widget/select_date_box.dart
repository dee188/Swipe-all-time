import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:scroll_date_picker/scroll_date_picker.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/date_picker.dart';

class SelectDateBox extends HookConsumerWidget {
  final Function(DateTime)? onChanged;
  final DateTime? maxDate;
  final DateTime? minDate;

  const SelectDateBox({
    super.key,
    this.onChanged,
    this.maxDate,
    this.minDate,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateState = ref.watch(datePickerProvider);
    final selectedDate = dateState.selectedDate ?? DateTime.now();

    return SizedBox(
      height: 250,
      child: ScrollDatePicker(
        maximumDate: maxDate,
        minimumDate: minDate,
        selectedDate: selectedDate,
        viewType: [
          DatePickerViewType.day,
          DatePickerViewType.month,
          DatePickerViewType.year,
        ],
        locale: const Locale('en'),
        options: DatePickerOptions(
          backgroundColor: context.backgroundColor,
        ),
        scrollViewOptions: DatePickerScrollViewOptions(
          day: ScrollViewDetailOptions(
            textStyle: GoogleFonts.lato(
              fontSize: 16,
              color: context.blackColor,
            ),
            alignment: Alignment.centerLeft,
            selectedTextStyle: GoogleFonts.lato(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: context.blackColor,
            ),
          ),
          month: ScrollViewDetailOptions(
            textStyle: GoogleFonts.lato(
              fontSize: 16,
              color: context.blackColor,
            ),
            margin: EdgeInsets.symmetric(horizontal: 50.w),
            alignment: Alignment.center,
            selectedTextStyle: GoogleFonts.lato(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: context.blackColor,
            ),
          ),
          year: ScrollViewDetailOptions(
            textStyle: GoogleFonts.lato(
              fontSize: 16,
              color: context.blackColor,
            ),
            alignment: Alignment.centerRight,
            selectedTextStyle: GoogleFonts.lato(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: context.blackColor,
            ),
          ),
        ),
        onDateTimeChanged: (DateTime value) {
          ref.read(datePickerProvider.notifier).setDate(value);
          onChanged?.call(value);
        },
      ),
    );
  }
}
