import 'dart:async';

import 'package:alarm/alarm.dart';
import 'package:alarm/utils/alarm_set.dart';
import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';

class AppAlarmRingingScreen extends StatefulWidget {
  const AppAlarmRingingScreen({required this.alarmSettings, super.key});

  final AlarmSettings alarmSettings;

  @override
  State<AppAlarmRingingScreen> createState() => _AppAlarmRingingScreenState();
}

class _AppAlarmRingingScreenState extends State<AppAlarmRingingScreen> {
  static final _log = Logger('AppAlarmRingingScreenState');

  StreamSubscription<AlarmSet>? _ringingSubscription;

  @override
  void initState() {
    super.initState();
    _ringingSubscription = Alarm.ringing.listen((alarms) {
      if (alarms.containsId(widget.alarmSettings.id)) return;
      _log.info('Alarm ${widget.alarmSettings.id} stopped ringing.');
      _ringingSubscription?.cancel();
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  void dispose() {
    _ringingSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            CustomText(
              text:
                  'Your alarm (${widget.alarmSettings.notificationSettings.title}) is ringing...',
              size: 18,
              isCenter: true,
              weight: FontWeight.w700,
            ),
            const Text('🔔', style: TextStyle(fontSize: 50)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SwipeButton(
                  onClick: () async => Alarm.set(
                    alarmSettings: widget.alarmSettings.copyWith(
                      dateTime: DateTime.now().add(const Duration(minutes: 5)),
                    ),
                  ),
                  width: 120,
                  text: 'Snooze',
                ),
                SwipeButton(
                  onClick: () async => Alarm.stop(widget.alarmSettings.id),
                  width: 120,
                  text: 'Stop',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
