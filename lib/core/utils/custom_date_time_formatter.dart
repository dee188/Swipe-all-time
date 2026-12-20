String formatDate(DateTime dateTime) {
  // Get the day, month, and year
  int day = dateTime.day;
  String month = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ][dateTime.month - 1];
  int year = dateTime.year;

  // Determine the ordinal suffix
  String suffix;
  if (day % 10 == 1 && day != 11) {
    suffix = 'st';
  } else if (day % 10 == 2 && day != 12) {
    suffix = 'nd';
  } else if (day % 10 == 3 && day != 13) {
    suffix = 'rd';
  } else {
    suffix = 'th';
  }

  // Format the date
  return '$day$suffix $month, $year';
}
