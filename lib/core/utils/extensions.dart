import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'core_utils_exporter.dart';

extension MediaQueryValue on BuildContext {
  double get deviceHeight => MediaQuery.of(this).size.height;
  double get deviceWidth => MediaQuery.of(this).size.width;
  bool get isSmallDevice => deviceWidth < 360 || deviceHeight < 640;
  double get toPadding => MediaQuery.of(this).viewPadding.top;
  double get bottom => MediaQuery.of(this).viewInsets.bottom;
}

extension TimeFormat on DateTime {
  String get chatHeader {
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    DateTime inputDate = DateTime(year, month, day);
    Duration difference = today.difference(inputDate);

    if (difference.inDays == 0) {
      return "Today";
    } else if (difference.inDays == 1) {
      return "Yesterday";
    } else if (difference.inDays < 7) {
      return DateFormat('EEEE').format(this); // "Wednesday"
    } else {
      return "$day${HelperFunctions.getDaySuffix(day)} ${DateFormat('MMM').format(this)}, $year"; // " 9th july, 2025 "
    }
  }

  String get myAge {
    DateTime now = DateTime.now();
    DateTime inputDate = DateTime(year, month, day);
    Duration difference = now.difference(inputDate);

    return (difference.inDays ~/ 365).toStringAsFixed(0);
  }
}
