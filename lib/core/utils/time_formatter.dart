import 'package:flutter/services.dart';

class TimeTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // If deleting text, allow it without reformatting
    if (newValue.text.length < oldValue.text.length) {
      return newValue;
    }

    // Extract digits only
    String digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    // Limit to 4 digits total (2 for hour, 2 for minute)
    if (digitsOnly.length > 4) {
      digitsOnly = digitsOnly.substring(0, 4);
    }

    // Track cursor position relative to the input
    int selectionIndex = newValue.selection.end;
    String formatted = '';

    // Format based on number of digits
    if (digitsOnly.isEmpty) {
      return newValue;
    } else if (digitsOnly.length == 1) {
      // Single digit - could be first digit of hour
      int digit = int.parse(digitsOnly);
      if (digit > 1) {
        // If first digit > 1, pad with 0 (e.g., "2" becomes "02:")
        formatted = '0$digit:';
        selectionIndex = 3; // Position after colon
      } else {
        // Otherwise, keep as is (waiting for second digit)
        formatted = digitsOnly;
        selectionIndex = 1;
      }
    } else if (digitsOnly.length == 2) {
      // Two digits - complete hour
      int hour = int.parse(digitsOnly);
      if (hour > 12) {
        // If hour > 12, set to 12
        formatted = '12:';
      } else if (hour == 0) {
        // If hour = 0, set to 12 (assuming 12-hour format)
        formatted = '12:';
      } else {
        formatted = '${digitsOnly.padLeft(2, '0')}:';
      }
      selectionIndex = 3; // Position after colon
    } else if (digitsOnly.length == 3) {
      // Three digits - hour plus first digit of minute
      String hourStr = digitsOnly.substring(0, 2);
      String minuteFirstDigit = digitsOnly.substring(2, 3);

      int hour = int.parse(hourStr);
      if (hour > 12) hour = 12;
      if (hour == 0) hour = 12;

      formatted = '${hour.toString().padLeft(2, '0')}:$minuteFirstDigit';
      selectionIndex = 4;
    } else if (digitsOnly.length == 4) {
      // Four digits - complete time
      String hourStr = digitsOnly.substring(0, 2);
      String minuteStr = digitsOnly.substring(2, 4);

      int hour = int.parse(hourStr);
      int minute = int.parse(minuteStr);

      // Apply constraints
      if (hour > 12) hour = 12;
      if (hour == 0) hour = 12;
      if (minute > 59) minute = 59;

      formatted =
          '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
      selectionIndex = 5;
    }

    // Handle colon in input
    if (newValue.text.contains(':') &&
        !oldValue.text.contains(':') &&
        formatted.contains(':')) {
      // If user just typed a colon, don't add another one
      selectionIndex = newValue.selection.end;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: selectionIndex),
    );
  }
}

///
///
///
class TimeTextInputFormatter2 extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    String text = newValue.text;

    // Allow only digits and colon
    String filteredText = text.replaceAll(RegExp(r'[^0-9:]'), '');

    // Ensure colon is only at position 2
    if (filteredText.length > 2 && filteredText[2] != ':') {
      filteredText =
          '${filteredText.substring(0, 2)}:${filteredText.substring(2)}';
    }

    // Limit to 5 characters (hh:mm)
    if (filteredText.length > 5) {
      filteredText = filteredText.substring(0, 5);
    }

    return TextEditingValue(
      text: filteredText,
      selection: TextSelection.collapsed(offset: filteredText.length),
    );
  }
}
