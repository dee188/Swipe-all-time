import 'dart:io';

import 'package:intl/intl.dart';

String formatMoney({
  required String amount,
  int? digitDecimal,
  String? currency,
}) {
  String formatMoney = NumberFormat.simpleCurrency(
    locale: Platform.localeName,
    decimalDigits: digitDecimal ?? 0,
    name: currency,
  ).format(double.parse(amount));
  return formatMoney;
}
