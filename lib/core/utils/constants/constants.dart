import 'package:flutter/cupertino.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';

class Constants {
  static BuildContext? context;
  static WidgetRef? genRef;
  static String activeUrl = "stageBaseUrl";
  static const double pageHorizontalPadding = 20;
  static double titleTextSize = context!.isSmallDevice ? 35 : 52;
  static double buttonTextSize = context!.isSmallDevice ? 13 : 16;
}
