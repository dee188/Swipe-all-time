import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:swipe/cores/others/logger_service.dart';

class AppAnalytics {
  AppAnalytics._();
  int counter = 0;
  static final analytics = FirebaseAnalytics.instance;

  void incrementCounter() {
    counter++;
  }

  static void logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    try {
      await analytics.logEvent(
        name: name,
        parameters: parameters,
      );
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'Analytics cant logEvent',
        errorCode: 'Analytics error',
      );
    }
  }
}

class AnalyticsLoggingScreen extends StatefulWidget {
  final Widget child;

  const AnalyticsLoggingScreen({super.key, required this.child});

  @override
  State<AnalyticsLoggingScreen> createState() => _AnalyticsLoggingScreenState();
}

class _AnalyticsLoggingScreenState extends State<AnalyticsLoggingScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // add setCurrentScreeninstead of initState because might not always give you the
    // expected results because initState() is called before the widget
    // is fully initialized, so the screen might not be visible yet.
    // AnalyticsService().logScreenView(context);
  }

  @override
  Widget build(BuildContext context) {
    // Log the screen view
    // AnalyticsService().logScreenView(context);
    log.d('CURRENT SCREEN ${widget.child}');
    return widget.child;
  }
}
