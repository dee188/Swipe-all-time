import 'dart:async';

import 'package:alarm/alarm.dart';
import 'package:alarm/utils/alarm_set.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/navigation/nav.dart';
import 'package:swipe/cores/others/logger_service.dart';

import 'exact_permission.dart';
import 'notification.dart';
import 'ring.dart';

class AlarmNotifier extends StateNotifier<AlarmState> {
  AlarmNotifier() : super(AlarmState(alarms: [])) {
    init();
  }

  AlarmNotificationHandler? alarmNotifications;
  StreamSubscription<AlarmSet>? ringSubscription;
  StreamSubscription<AlarmSet>? updateSubscription;

  bool creating = false;
  DateTime selectedDateTime = DateTime.now().add(const Duration(minutes: 1));
  bool loopAudio = true;
  AlarmSettings? alarmSettings;
  bool vibrate = true;
  double? volume;
  Duration? fadeDuration;
  bool staircaseFade = false;
  String assetAudio = 'assets/sound/marimba.mp3';

  /// INITIALIZATION
  Future<void> init() async {
    try {
      await AlarmPermissions.checkNotificationPermission();
      await AlarmPermissions.checkAndroidScheduleExactAlarmPermission();

      await Alarm.init(); // REQUIRED for background mode
      alarmNotifications = AlarmNotificationHandler();
      await loadAlarms();

      // RING LISTENER (background safe)
      ringSubscription?.cancel();
      ringSubscription = Alarm.ringing.listen((alarmSet) {
        onAlarmTriggered(alarmSet);
      });

      // ALARM UPDATE LISTENER
      updateSubscription?.cancel();
      updateSubscription = Alarm.scheduled.listen((_) async {
        await loadAlarms();
      });
    } catch (e) {
      log.d("❌ Alarm init error: $e");
    }
  }

  /// LOAD ALARMS
  Future<void> loadAlarms() async {
    try {
      final updated = await Alarm.getAlarms();
      updated.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      state = state.copyWith(alarms: updated);
    } catch (e) {
      log.d("❌ Error loading alarms: $e");
    }
  }

  /// ALARM TRIGGERED (background + foreground compatible)
  Future<void> onAlarmTriggered(AlarmSet set) async {
    if (set.alarms.isEmpty) return;
    final triggered = set.alarms.first;

    log.d("⏰ Alarm Triggered: ${triggered.id}");

    // Ensure Flutter has time to attach navigator/key in background
    Future.delayed(const Duration(milliseconds: 300), () {
      final nav = Nav.nav;

      if (nav == null) {
        log.d("❌ Cannot navigate: Nav.key not initialized");
        return;
      }

      nav.push(
        MaterialPageRoute(
          builder: (_) => AppAlarmRingingScreen(
            alarmSettings: triggered,
          ),
        ),
      );
    });

    await loadAlarms();
  }

  /// ------- SETTINGS INITIALIZATION ----------
  void initSettings(AlarmSettings alarmSettingsInfo) {
    creating = false;
    alarmSettings = alarmSettingsInfo;
    selectedDateTime = alarmSettingsInfo.dateTime;
    loopAudio = alarmSettingsInfo.loopAudio;
    vibrate = alarmSettingsInfo.vibrate;
    volume = alarmSettingsInfo.volumeSettings.volume;
    fadeDuration = alarmSettingsInfo.volumeSettings.fadeDuration;
    staircaseFade = alarmSettingsInfo.volumeSettings.fadeSteps.isNotEmpty;
    assetAudio = alarmSettingsInfo.assetAudioPath!;
  }

  void initNewAlarm() {
    creating = true;
    selectedDateTime =
        DateTime.now().add(const Duration(minutes: 1)).copyWith(second: 0);
    loopAudio = true;
    vibrate = true;
    volume = 1.0;
    fadeDuration = null;
    staircaseFade = false;
    assetAudio = 'assets/sound/marimba.mp3';
  }

  /// ------- BUILD SETTINGS ----------
  AlarmSettings buildAlarmSettings() {
    final id = creating
        ? (DateTime.now().millisecondsSinceEpoch % 100000)
        : alarmSettings!.id;

    VolumeSettings volumeSettings;
    if (staircaseFade) {
      volumeSettings = VolumeSettings.staircaseFade(
        volume: volume,
        fadeSteps: [
          VolumeFadeStep(Duration.zero, 0),
          VolumeFadeStep(const Duration(seconds: 15), 0.03),
          VolumeFadeStep(const Duration(seconds: 20), 0.5),
          VolumeFadeStep(const Duration(seconds: 30), 1),
        ],
      );
    } else if (fadeDuration != null) {
      volumeSettings =
          VolumeSettings.fade(volume: volume, fadeDuration: fadeDuration!);
    } else {
      volumeSettings = VolumeSettings.fixed(volume: volume);
    }

    return AlarmSettings(
      id: id,
      dateTime: selectedDateTime,
      loopAudio: loopAudio,
      vibrate: vibrate,
      assetAudioPath: assetAudio,
      volumeSettings: volumeSettings,
      allowAlarmOverlap: false,
      notificationSettings: NotificationSettings(
        title: alarmSettings?.notificationSettings.title ?? "Alarm",
        body: alarmSettings?.notificationSettings.body ??
            "Your alarm is ringing.",
        stopButton: "Stop",
        icon: "notification_icon",
      ),
      payload: alarmSettings?.payload,
    );
  }

  /// SAVE ALARM
  Future<bool> saveAlarm() async {
    if (state.isLoading == true) return false;

    try {
      state = state.copyWith(isLoading: true);

      final newSettings = buildAlarmSettings();
      final result = await Alarm.set(alarmSettings: newSettings);

      if (result) {
        alarmSettings = newSettings;
        await loadAlarms();
      }

      state = state.copyWith(isLoading: false);
      return result;
    } catch (e) {
      log.d("❌ Error saving alarm: $e");
      state = state.copyWith(isLoading: false);
      return false;
    }
  }

  /// DELETE
  Future<bool> deleteAlarm() async {
    if (alarmSettings == null) return false;

    try {
      state = state.copyWith(isLoading: true);

      final result = await Alarm.stop(alarmSettings!.id);
      if (result) {
        await loadAlarms();
        Nav.nav?.pop(); // safe pop
      }

      state = state.copyWith(isLoading: false);
      return result;
    } catch (e) {
      log.d("❌ Delete error: $e");
      state = state.copyWith(isLoading: false);
      return false;
    }
  }

  /// CREATE FROM QUICK FUNCTION
  Future<bool> createAlarm({
    required DateTime time,
    required String title,
    required String id,
    required String description,
  }) async {
    try {
      state = state.copyWith(isLoading: true);

      // Remove existing with same payload
      for (final alarm in state.alarms) {
        if (alarm.payload == id) {
          await Alarm.stop(alarm.id);
        }
      }

      final newSettings = AlarmSettings(
        id: DateTime.now().millisecondsSinceEpoch % 100000,
        dateTime: time,
        assetAudioPath: "assets/sound/marimba.mp3",
        volumeSettings: VolumeSettings.staircaseFade(fadeSteps: [
          VolumeFadeStep(Duration.zero, 0),
          VolumeFadeStep(const Duration(seconds: 15), 0.03),
          VolumeFadeStep(const Duration(seconds: 20), 0.5),
          VolumeFadeStep(const Duration(seconds: 30), 1),
        ]),
        payload: id,
        notificationSettings: NotificationSettings(
          title: title,
          body: description,
          stopButton: "Stop Alarm",
          icon: "notification_icon",
        ),
      );

      final result = await Alarm.set(alarmSettings: newSettings);

      if (result) await loadAlarms();

      state = state.copyWith(isLoading: false);
      return result;
    } catch (e) {
      log.d("❌ Create alarm error: $e");
      state = state.copyWith(isLoading: false);
      return false;
    }
  }

  @override
  void dispose() {
    ringSubscription?.cancel();
    updateSubscription?.cancel();
    super.dispose();
  }
}

/// PROVIDER
final alarmProvider = StateNotifierProvider<AlarmNotifier, AlarmState>((ref) {
  return AlarmNotifier();
});

/// STATE
class AlarmState {
  final List<AlarmSettings> alarms;
  final bool? isLoading;

  AlarmState({required this.alarms, this.isLoading});

  AlarmState copyWith({
    List<AlarmSettings>? alarms,
    bool? isLoading,
  }) {
    return AlarmState(
      alarms: alarms ?? this.alarms,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// import 'dart:async';

// import 'package:alarm/alarm.dart';
// import 'package:alarm/utils/alarm_set.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';

// import 'exact_permission.dart';
// import 'notification.dart';
// import 'ring.dart';

// class AlarmNotifier extends StateNotifier<AlarmState> {
//   AlarmNotifier() : super(AlarmState(alarms: [])) {
//     init();
//   }

//   AlarmNotificationHandler? alarmNotifications;
//   StreamSubscription<AlarmSet>? ringSubscription;
//   StreamSubscription<AlarmSet>? updateSubscription;
//   bool creating = false;
//   DateTime selectedDateTime = DateTime.now().add(const Duration(minutes: 1));
//   bool loopAudio = true;
//   AlarmSettings? alarmSettings;
//   bool vibrate = true;
//   double? volume;
//   Duration? fadeDuration;
//   bool staircaseFade = false;
//   String assetAudio = 'assets/sound/marimba.mp3';

//   Future<void> init() async {
//     try {
//       await AlarmPermissions.checkNotificationPermission();
//       await AlarmPermissions.checkAndroidScheduleExactAlarmPermission();

//       await loadAlarms();

//       // Use instance variables instead of static variables
//       ringSubscription?.cancel(); // Cancel any existing subscription
//       ringSubscription = Alarm.ringing.listen(ringingAlarmsChanged);

//       updateSubscription?.cancel(); // Cancel any existing subscription
//       updateSubscription = Alarm.scheduled.listen((_) async {
//         await loadAlarms();
//       });

//       alarmNotifications = AlarmNotificationHandler();
//     } catch (e) {
//       log.d('Error initializing AlarmNotifier: $e');
//     }
//   }

//   Future<void> loadAlarms() async {
//     try {
//       final updatedAlarms = await Alarm.getAlarms();
//       // Fix sorting logic: use -1 when a is before b, 1 when a is after b
//       updatedAlarms.sort((a, b) => a.dateTime.isBefore(b.dateTime) ? -1 : 1);
//       state = state.copyWith(alarms: updatedAlarms);
//     } catch (e) {
//       log.d('Error loading alarms: $e');
//     }
//   }

//   Future<void> ringingAlarmsChanged(AlarmSet alarms) async {
//     try {
//       if (alarms.alarms.isEmpty) return;

//       // Use async/await properly
//       await Navigator.push(
//         Get.context!,
//         MaterialPageRoute<void>(
//           builder: (context) =>
//               AppAlarmRingingScreen(alarmSettings: alarms.alarms.first),
//         ),
//       );

//       await loadAlarms(); // Reload alarms after handling the ring
//     } catch (e) {
//       log.d('Error handling ringing alarm: $e');
//     }
//   }

//   void initSettings(AlarmSettings alarmSettingsInfo) {
//     creating = false;
//     alarmSettings = alarmSettingsInfo;
//     selectedDateTime = alarmSettingsInfo.dateTime;
//     loopAudio = alarmSettingsInfo.loopAudio;
//     vibrate = alarmSettingsInfo.vibrate;
//     volume = alarmSettingsInfo.volumeSettings.volume;
//     fadeDuration = alarmSettingsInfo.volumeSettings.fadeDuration;
//     staircaseFade = alarmSettingsInfo.volumeSettings.fadeSteps.isNotEmpty;
//     assetAudio = alarmSettingsInfo.assetAudioPath;
//   }

//   void initNewAlarm() {
//     creating = true;
//     selectedDateTime = DateTime.now().add(const Duration(minutes: 1));
//     selectedDateTime = selectedDateTime.copyWith(second: 0, millisecond: 0);
//     loopAudio = true;
//     vibrate = true;
//     volume = 1.0; // Default volume
//     fadeDuration = null;
//     staircaseFade = false;
//     assetAudio = 'assets/sound/marimba.mp3';
//   }

//   AlarmSettings buildAlarmSettings() {
//     final int id;

//     if (creating) {
//       id = DateTime.now().millisecondsSinceEpoch % 10000 + 1;
//     } else {
//       id = alarmSettings!.id;
//     }

//     final VolumeSettings volumeSettings;
//     if (staircaseFade) {
//       volumeSettings = VolumeSettings.staircaseFade(
//         volume: volume,
//         fadeSteps: [
//           VolumeFadeStep(Duration.zero, 0),
//           VolumeFadeStep(const Duration(seconds: 15), 0.03),
//           VolumeFadeStep(const Duration(seconds: 20), 0.5),
//           VolumeFadeStep(const Duration(seconds: 30), 1),
//         ],
//       );
//     } else if (fadeDuration != null) {
//       volumeSettings = VolumeSettings.fade(
//         volume: volume,
//         fadeDuration: fadeDuration!,
//       );
//     } else {
//       volumeSettings = VolumeSettings.fixed(volume: volume);
//     }

//     final NotificationSettings notificationSettings;
//     if (creating) {
//       notificationSettings = NotificationSettings(
//         title: 'Alarm',
//         body: 'Alarm is ringing',
//         stopButton: 'Stop',
//         icon: 'notification_icon',
//       );
//     } else {
//       notificationSettings = alarmSettings!.notificationSettings;
//     }

//     final newAlarmSettings = AlarmSettings(
//       id: id,
//       dateTime: selectedDateTime,
//       loopAudio: loopAudio,
//       vibrate: vibrate,
//       assetAudioPath: assetAudio,
//       volumeSettings: volumeSettings,
//       allowAlarmOverlap: true,
//       notificationSettings: notificationSettings,
//       payload: alarmSettings?.payload,
//     );

//     return newAlarmSettings;
//   }

//   Future<bool> saveAlarm() async {
//     if (state.isLoading ?? false) return false;

//     try {
//       state = state.copyWith(isLoading: true);

//       final newSettings = buildAlarmSettings();
//       final result = await Alarm.set(alarmSettings: newSettings);

//       // Update local state with the new settings
//       if (result) {
//         alarmSettings = newSettings; // Update the stored alarm settings
//         await loadAlarms(); // Reload all alarms to ensure consistency
//       }

//       state = state.copyWith(isLoading: false);
//       return result;
//     } catch (e) {
//       log.d('Error saving alarm: $e');
//       state = state.copyWith(isLoading: false);
//       return false;
//     }
//   }

//   Future<bool> deleteAlarm() async {
//     if (alarmSettings == null) return false;

//     try {
//       state = state.copyWith(isLoading: true);
//       final result = await Alarm.stop(alarmSettings!.id);

//       if (result) {
//         await loadAlarms(); // Reload alarms after deletion
//         if (mounted) Get.back();
//       }

//       state = state.copyWith(isLoading: false);
//       return result;
//     } catch (e) {
//       log.d('Error deleting alarm: $e');
//       state = state.copyWith(isLoading: false);
//       return false;
//     }
//   }

//   Future<bool> createAlarm(
//       {required DateTime time,
//       required String title,
//       required String id,
//       required String description}) async {
//     try {
//       state = state.copyWith(isLoading: true);

//       // First, find and stop any existing alarm with the same payload ID
//       final List<AlarmSettings> currentAlarms = state.alarms;
//       for (AlarmSettings alarm in currentAlarms) {
//         if (alarm.payload == id) {
//           log.d(
//               "Found previous alarm with matching ID, stopping it first");
//           await Alarm.stop(alarm.id);
//           break;
//         }
//       }

//       // Create new settings directly
//       final AlarmSettings newSettings = AlarmSettings(
//         id: DateTime.now().millisecondsSinceEpoch % 10000 + 1,
//         dateTime: time,
//         assetAudioPath: "assets/sound/not_blank.mp3",
//         volumeSettings: VolumeSettings.staircaseFade(fadeSteps: [
//           VolumeFadeStep(Duration.zero, 0),
//           VolumeFadeStep(const Duration(seconds: 15), 0.03),
//           VolumeFadeStep(const Duration(seconds: 20), 0.5),
//           VolumeFadeStep(const Duration(seconds: 30), 1),
//         ]),
//         payload: id,
//         notificationSettings: NotificationSettings(
//           title: title,
//           body: description,
//           stopButton: 'Stop the alarm',
//           icon: 'notification_icon',
//         ),
//       );

//       // Set the alarm directly
//       final result = await Alarm.set(alarmSettings: newSettings);

//       // If successful, update our state
//       if (result) {
//         await loadAlarms();
//       }

//       state = state.copyWith(isLoading: false);
//       return result;
//     } catch (e) {
//       log.d('Error creating alarm: $e');
//       state = state.copyWith(isLoading: false);
//       return false;
//     }
//   }

//   @override
//   void dispose() {
//     ringSubscription?.cancel();
//     updateSubscription?.cancel();
//     super.dispose();
//   }
// }

// final alarmProvider = StateNotifierProvider<AlarmNotifier, AlarmState>((_) {
//   return AlarmNotifier();
// });

// class AlarmState {
//   final List<AlarmSettings> alarms;
//   final bool? isLoading;

//   AlarmState({required this.alarms, this.isLoading});

//   AlarmState copyWith({
//     List<AlarmSettings>? alarms,
//     bool? isLoading,
//   }) {
//     return AlarmState(
//       alarms: alarms ?? this.alarms,
//       isLoading: isLoading ?? this.isLoading,
//     );
//   }
// }
