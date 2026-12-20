import 'package:hooks_riverpod/hooks_riverpod.dart';

final datePickerProvider =
    StateNotifierProvider<DatePickerNotifier, DatePickerState>((ref) {
  return DatePickerNotifier();
});

class DatePickerState {
  final DateTime? selectedDate;

  DatePickerState({this.selectedDate});
}

class DatePickerNotifier extends StateNotifier<DatePickerState> {
  DatePickerNotifier() : super(DatePickerState());

  void setDate(DateTime date) {
    state = DatePickerState(selectedDate: date);
  }
}
