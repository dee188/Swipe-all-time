// app_startup.dart
// ───────────────────────────────────────────────────────────────────────────
// One-stop bootstrap:  ▸ Firebase ▸ Crashlytics ▸ Hive ▸ RemoteConfig
//                      ▸ FCM & local-notifications  (iOS + Android)
//                      ▸ Agora incoming call handler integration
// ───────────────────────────────────────────────────────────────────────────

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:alarm/alarm.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:swipe/core/local_data/local_data.dart';
import 'package:swipe/core/utils/config_reader.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/cores/others/remote_config.dart';
import 'package:swipe/firebase_options.dart';
import 'package:swipe/modules/chat/domain/audio_call_provider.dart';
import 'package:swipe/modules/chat/domain/states/agora_state.dart';
import 'package:swipe/modules/chat/presentation/audio_call/view/audio_call_views_exporter.dart';
import 'package:swipe/res/string_extension.dart';

import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/core/utils/constants/constants.dart';
import 'package:swipe/modules/chat/data/model/user_data.dart';
import 'package:swipe/modules/chat/domain/chat_room.dart';
import 'package:swipe/modules/conversations/data/models/all_models.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:get/get.dart';

import 'config/route/deep_link_service.dart';

/// Public 1-liner: call `AppInitializer.initialize()` before `runApp()`.
class AppInitializer {
  static bool _booted = false;

  static Future<void> initialize() async {
    if (_booted) return;
    _booted = true;

    await _initFirebase();
    await _initHive();
    await _initCrashlytics();
    await _saveDeviceId();
    await _saveDeviceName();

    // Initialize notifications (safe, no context yet)
    await NotificationsController().initialize();

    if (!kDebugMode) await NotificationsController().getToken();

    await _initRemoteConfig();
    await _cacheAppVersion();
    await Alarm.init();
    await ConfigReader.initialize();
    await LocalDataHandler.init();
    await HelperFunctions.loadImages();

    // Initialize other services
    await initServices();
  }

  static Future<void> initServices() async {
    log.d('Initializing services...');
    await FlutterBranchSdk.init(enableLogging: true);
    DeepLinkingHandler.init();
    log.d('All services initialized');
  }

  // ────────────────────────────────────────────────────────────────────────
  static Future<void> _initFirebase() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        name: 'soulswipe',
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  }

  static Future<void> _initCrashlytics() async {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
  }

  static Future<void> _initHive() async {
    final dir = await getApplicationDocumentsDirectory();
    Hive.init(dir.path);
    await Hive.openBox<dynamic>('app_hive');
  }

  static Future<void> _saveDeviceId() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    String? deviceId;

    if (Platform.isAndroid) {
      deviceId = (await deviceInfo.androidInfo).id;
    } else if (Platform.isIOS) {
      deviceId = (await deviceInfo.iosInfo).identifierForVendor;
    }

    if (HiveStorage.deviceId.isEmpty) {
      HiveStorage.deviceId = deviceId ?? '';
    }
    log.d("Device ID: $deviceId \n Stored ID: ${HiveStorage.deviceId}");
  }

  static Future<void> _saveDeviceName() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    String? deviceName;

    if (Platform.isAndroid) {
      final info = await deviceInfo.androidInfo;
      deviceName = "${info.manufacturer} ${info.model}";
    } else if (Platform.isIOS) {
      final info = await deviceInfo.iosInfo;
      deviceName = info.utsname.machine;
    } else if (kIsWeb) {
      deviceName = "Web Browser";
    }

    if (HiveStorage.deviceName.isEmpty) {
      HiveStorage.deviceName = deviceName ?? 'Unknown Device';
    }

    log.d("Device Name: $deviceName \n Stored Name: ${HiveStorage.deviceName}");
  }

  static Future<void> _initRemoteConfig() async {
    final container = ProviderContainer();
    final rc = container.read(remoteConfigServiceProvider);
    try {
      await rc.initialize();
      log.d('✅ Remote Config initialised');
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'Remote-Config init failed',
      );
    }
  }

  static Future<void> _cacheAppVersion() async {
    final p = await PackageInfo.fromPlatform();
    HiveStorage.appVersion = p.version;
    log.d('App v${p.version}+${p.buildNumber}');
  }
}

// ───────────────────────────────────────────────────────────────────────────
// INCOMING CALL HANDLER (Firebase → Agora + UI)
// ───────────────────────────────────────────────────────────────────────────

Future<void> handleIncomingCallFCM({
  required RemoteMessage message,
  required WidgetRef ref,
  required BuildContext context,
}) async {
  try {
    if (message.data['type'] != 'incoming_call') return;

    final data = message.data;
    final caller = data['caller'] != null
        ? Map<String, dynamic>.from(jsonDecode(data['caller']))
        : {};
    final call = data['callInfo'] != null
        ? Map<String, dynamic>.from(jsonDecode(data['callInfo']))
        : {};

    final callerInfo = CallUserInfo(
      name: caller['name'] ?? 'Unknown',
      profileImageUrl: caller['profileImageUrl'] ?? '',
    );

    final callInfo = CallInfo(
      appId: call['appId'] ?? '',
      channel: call['channel'] ?? '',
      token: call['token'] ?? '',
      userId: int.tryParse(call['userId'].toString()) ?? 0,
    );

    ref.read(agoraProvider.notifier).updateAgoraState({
      "callInfo": callInfo,
      "isHost": false,
      "callerInfo": callerInfo,
    });

    // Play ringtone
    ref.read(agoraProvider.notifier).playIncomingCallSound();

    // Navigate to incoming call screen
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(builder: (_) => const IncomingCallView()),
    );
  } catch (e, s) {
    LoggerService.logError(
      error: e,
      stackTrace: s,
      reason: 'Error handling incoming call FCM',
    );
  }
}

// ───────────────────────────────────────────────────────────────────────────
// NOTIFICATIONS CONTROLLER (Push + Local)
// ───────────────────────────────────────────────────────────────────────────

final NotificationsController notificationController =
    NotificationsController();

class NotificationsController {
  NotificationsController._internal();
  static final NotificationsController _instance =
      NotificationsController._internal();
  factory NotificationsController() => _instance;

  final FlutterLocalNotificationsPlugin _fln =
      FlutterLocalNotificationsPlugin();
  bool _initialised = false;

  /// Call once (AppInitializer already does this).
  Future<void> initialize({
    WidgetRef? ref,
    BuildContext? context,
  }) async {
    if (_initialised) return;
    _initialised = true;

    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );

    await _fln.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse r) async {
        switch (r.actionId) {
          case 'ACCEPT_ACTION':
            ref?.read(agoraProvider.notifier).playIncomingCallSound();
            if (context != null && context.mounted) {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(builder: (_) => const IncomingCallView()),
              );
            }
            break;
          case 'DECLINE_ACTION':
            ref?.read(agoraProvider.notifier).endCallSession();
            _fln.cancel(999);
            break;
          default:
            break;
        }
      },
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Only call _setupInteractMessages if context is available (e.g., after runApp)
    if (context != null && context.mounted) {
      _setupInteractMessages(ref: ref, context: context);
    }
  }

  void requestPermission() async {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  // Handle any incoming FCM message
  Future<void> messageHandler(RemoteMessage m,
      {WidgetRef? ref, BuildContext? context}) async {
    if (!_initialised) await initialize(ref: ref, context: context);

    // 🟣 Handle incoming call messages
    if (m.data['type'] == 'incoming_call' && ref != null && context != null) {
      if (context.mounted) {
        await handleIncomingCallFCM(message: m, ref: ref, context: context);
      }
      return;
    }

    final title =
        m.notification?.title ?? m.data['title'] ?? 'New notification';
    final body = m.notification?.body ?? m.data['body'] ?? '';

    const channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'Channel for important notifications',
      importance: Importance.high,
    );

    final bigText = BigTextStyleInformation(
      body,
      contentTitle: '<b>$title</b>',
      htmlFormatContentTitle: true,
      summaryText: body,
    );

    AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channel.id,
      channel.name,
      channelDescription: 'Full-screen incoming call notifications',
      importance: Importance.high,
      styleInformation: bigText,
      priority: Priority.high,
      fullScreenIntent: true, // ← forces heads-up / lock-screen display
      category: AndroidNotificationCategory.call,
      ongoing: true,
      autoCancel: false,
      sound: RawResourceAndroidNotificationSound('ring'),
      visibility: NotificationVisibility.public,
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction(
          'DECLINE_ACTION',
          'Decline',
          showsUserInterface: true,
          cancelNotification: true,
        ),
        AndroidNotificationAction(
          'ACCEPT_ACTION',
          'Accept',
          showsUserInterface: true,
          cancelNotification: true,
        ),
      ],
    );
    NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(
        presentSound: true,
        presentAlert: true,
        presentBadge: true,
      ),
    );

    await _fln.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      platformDetails,
      payload: jsonEncode(m.data),
    );
  }

  Future<void> _routeFromPayload(String? payload) async {
    if (payload == null) return;
    try {
      final data = jsonDecode(payload) as Map<String, dynamic>;
      log.d('🔔 Tapped → $data');

      if (data['type'] == 'chat') {
        final conversationId = data['conversationId'];
        final senderId = data['senderId'];
        final senderName = data['senderName'];
        final senderImage = data['senderImage'];

        if (conversationId != null && senderId != null) {
          final ref = Constants.genRef;
          if (ref != null) {
            final currentUser =
                ref.read(profileViewModelProvider).profileDetails;

            // Construct minimal objects for pre-initialization
            final otherUser = UserData(
              userId: senderId,
              fullName: senderName,
              profileImg: senderImage,
              id: senderId,
            );

            final conversation = Conversation(
              id: conversationId,
              userIds: [currentUser?.id ?? '', senderId],
              senderId: senderId,
              lastMessageAt: DateTime.now().millisecondsSinceEpoch,
              lastMessagePreview: '',
              createdAt: DateTime.now().millisecondsSinceEpoch,
              createdDateTime: DateTime.now(),
              updatedDateTime: DateTime.now(),
            );

            if (currentUser != null) {
              await ref.read(chatRoomProvider.notifier).preInitializeRoom(
                    conversation: conversation,
                    currentUser: UserData(
                      userId: currentUser.id,
                      fullName: currentUser.fullName,
                      profileImg: currentUser.profileImage,
                      id: currentUser.id,
                    ),
                    otherUser: otherUser,
                  );

              Get.toNamed(Routes.chatRoomScreen);
            }
          }
        }
      } else if (data['type'] == 'call') {
        // Handle incoming call notification
        final channel = data['channel'];
        final token = data['token'];
        final appId = data['appId'];
        final uid = data['uid'];
        final callerId = data['callerId'];
        final callerName = data['callerName'];
        final callerImage = data['callerImage'];

        if (channel != null && token != null && callerId != null) {
          final ref = Constants.genRef;
          if (ref != null) {
            // Set up Agora state with call info
            final callInfo = CallInfo(
              appId: appId,
              channel: channel,
              token: token,
              userId: uid != null ? int.tryParse(uid) : null,
            );

            final callerInfo = CallUserInfo(
              name: callerName ?? 'Unknown',
              profileImageUrl: callerImage ?? '',
            );

            ref.read(agoraProvider.notifier).updateAgoraState({
              'callInfo': callInfo,
              'isHost': false,
              'callerInfo': callerInfo,
            });

            // Play incoming call ringtone
            ref.read(agoraProvider.notifier).playIncomingCallSound();

            // Navigate to incoming call screen
            Get.toNamed(Routes.incomingAudioCallScreen);
          }
        }
      }
    } catch (e) {
      log.e('Error routing from payload: $e');
    }
  }

  Future<void> getToken() async {
    const topic = 'soulswipe';
    try {
      final fm = FirebaseMessaging.instance;

      await fm.requestPermission(alert: true, badge: true, sound: true);
      final token = await fm.getToken();
      HiveStorage.fcmToken = token ?? '';

      if (token != null) {
        await fm.subscribeToTopic(topic);
      }

      log.d("FCM TOKEN: ${HiveStorage.fcmToken}");
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'FCM token fetch failed',
      );
    }
  }

  void _setupInteractMessages({WidgetRef? ref, BuildContext? context}) async {
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) _routeFromPayload(jsonEncode(initial.data));

    FirebaseMessaging.onMessage.listen((m) {
      if (context!.mounted) {
        messageHandler(m, ref: ref, context: context);
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen(
      (m) => _routeFromPayload(jsonEncode(m.data)),
    );
  }

  Future<void> createLocalNotification({
    required String title,
    required String body,
  }) async {
    if (!_initialised) await initialize();

    const channel = AndroidNotificationChannel(
      'local_notifications',
      'Local notifications',
      description: 'Channel for local notifications',
      importance: Importance.high,
    );

    final bigText = BigTextStyleInformation(
      body,
      contentTitle: '<b>$title</b>',
      htmlFormatContentTitle: true,
      summaryText: body,
    );

    await _fln.show(
      Random().nextInt(1000),
      title.toTitleCase,
      body.toCapitalized,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.high,
          styleInformation: bigText,
        ),
        iOS: const DarwinNotificationDetails(
          presentSound: true,
          presentAlert: true,
          presentBadge: true,
        ),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────────────────────
// BACKGROUND / TERMINATED ISOLATE CALLBACKS
// ───────────────────────────────────────────────────────────────────────────

@pragma('vm:entry-point')
Future<void> notificationTapBackground(NotificationResponse r) async {
  await configureFirebaseForIsolate();
  await NotificationsController()._routeFromPayload(r.payload);
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage m) async {
  await configureFirebaseForIsolate();
  await NotificationsController().messageHandler(m);
}

Future<void> configureFirebaseForIsolate() async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      name: 'soulswipe',
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  await AppInitializer.initialize();
  await NotificationsController().initialize();
}
// // app_startup.dart
// // ───────────────────────────────────────────────────────────────────────────
// // One-stop bootstrap:  ▸ Firebase ▸ Crashlytics ▸ Hive ▸ RemoteConfig
// //                      ▸ FCM & local-notifications  (iOS + Android)
// // ───────────────────────────────────────────────────────────────────────────

// import 'dart:convert';
// import 'dart:io';
// import 'dart:math';

// import 'package:alarm/alarm.dart';
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_crashlytics/firebase_crashlytics.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:package_info_plus/package_info_plus.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:swipe/core/local_data/local_data.dart';
// import 'package:swipe/core/utils/config_reader.dart';
// import 'package:swipe/core/utils/helper_functions.dart';
// import 'package:swipe/cores/others/local_storage.dart';
// import 'package:swipe/cores/others/logger_service.dart';
// import 'package:swipe/cores/others/remote_config.dart';
// import 'package:swipe/firebase_options.dart';
// import 'package:swipe/res/string_extension.dart';

// import 'config/route/deep_link_service.dart';

// /// Public 1-liner: call `AppInitializer.initialize()` before `runApp()`.
// class AppInitializer {
//   static bool _booted = false;

//   static Future<void> initialize() async {
//     if (_booted) return;
//     _booted = true;

//     await _initFirebase();
//     await _initHive();
//     await _initCrashlytics();
//     await _saveDeviceId();
//     await _saveDeviceName();
//     // Notifications (foreground isolate)
//     await NotificationsController().initialize();
//     if (!kDebugMode) await NotificationsController().getToken();

//     await _initRemoteConfig();
//     _cacheAppVersion();
//     await Alarm.init();
//     await ConfigReader.initialize();
//     await LocalDataHandler.init();
//     await HelperFunctions.loadImages();
//     // Initialize services
//     await initServices();
//   }

// // Initialize services before app starts
//   static Future<void> initServices() async {
//     log.d('Initializing services...');
//     await FlutterBranchSdk.init(enableLogging: true);
//     DeepLinkingHandler.init();
//     log.d('All services initialized');
//   }

//   // ────────────────────────────────────────────────────────────────────────
//   static Future<void> _initFirebase() async {
//     if (Firebase.apps.isEmpty) {
//       await Firebase.initializeApp(
//         name: 'soulswipe',
//         options: DefaultFirebaseOptions.currentPlatform,
//       );
//     }
//   }

//   static Future<void> _initCrashlytics() async {
//     FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
//     await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
//   }

//   static Future<void> _initHive() async {
//     final dir = await getApplicationDocumentsDirectory();
//     Hive.init(dir.path);
//     await Hive.openBox<dynamic>('app_hive');
//   }

//   static Future<void> _saveDeviceId() async {
//     DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
//     String? deviceId;

//     if (Platform.isAndroid) {
//       deviceId = (await deviceInfo.androidInfo).id;
//     } else if (Platform.isIOS) {
//       deviceId = (await deviceInfo.iosInfo).identifierForVendor;
//     }

//     if (HiveStorage.deviceId.isEmpty) {
//       HiveStorage.deviceId = deviceId ?? '';
//     } else {}
//     log.d("Device ID: $deviceId \n Stored ID: ${HiveStorage.deviceId}");
//   }

//   static Future<void> _saveDeviceName() async {
//     DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
//     String? deviceName;

//     if (Platform.isAndroid) {
//       final info = await deviceInfo.androidInfo;
//       deviceName = "${info.manufacturer} ${info.model}";
//     } else if (Platform.isIOS) {
//       final info = await deviceInfo.iosInfo;
//       deviceName = info.utsname.machine; // e.g., iPhone14,2
//     } else if (kIsWeb) {
//       deviceName = "Web Browser";
//     }

//     if (HiveStorage.deviceName.isEmpty) {
//       HiveStorage.deviceName = deviceName ?? 'Unknown Device';
//     }

//     log.d("Device Name: $deviceName \n Stored Name: ${HiveStorage.deviceName}");
//   }

//   static Future<void> _initRemoteConfig() async {
//     final container = ProviderContainer();
//     final rc = container.read(remoteConfigServiceProvider);
//     try {
//       await rc.initialize();
//       log.d('✅ Remote Config initialised');
//     } catch (e, s) {
//       LoggerService.logError(
//         error: e,
//         stackTrace: s,
//         reason: 'Remote-Config init failed',
//       );
//     }
//   }

//   static Future<void> _cacheAppVersion() async {
//     final p = await PackageInfo.fromPlatform();
//     HiveStorage.appVersion = p.version;
//     log.d('App v${p.version}+${p.buildNumber}');
//   }
// }

// // ───────────────────────────────────────────────────────────────────────────
// // NOTIFICATIONS  (push + local)
// // ───────────────────────────────────────────────────────────────────────────

// final NotificationsController notificationController =
//     NotificationsController();

// class NotificationsController {
//   NotificationsController._internal();
//   static final NotificationsController _instance =
//       NotificationsController._internal();
//   factory NotificationsController() => _instance;

//   final FlutterLocalNotificationsPlugin _fln =
//       FlutterLocalNotificationsPlugin();
//   bool _initialised = false;

//   /// Call once (AppInitializer already does this).
//   Future<void> initialize() async {
//     if (_initialised) return;
//     _initialised = true;

//     // ---- Local-notifications set-up ----------------------------
//     const initSettings = InitializationSettings(
//       android: AndroidInitializationSettings('@mipmap/ic_launcher'),
//       iOS: DarwinInitializationSettings(),
//     );

//     await _fln.initialize(
//       initSettings,
//       onDidReceiveNotificationResponse: _onTap,
//       onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
//     );

//     FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
//     _setupInteractMessages();
//   }

//   // ---- FCM permissions + listeners ---------------------------
//   void requestPermission() async {
//     await FirebaseMessaging.instance.requestPermission(
//       alert: true,
//       badge: true,
//       sound: true,
//     );
//   }

//   // ──────────────────────────────────────────────────────────────
//   // INCOMING MESSAGES (any state)
//   // ──────────────────────────────────────────────────────────────
//   Future<void> messageHandler(RemoteMessage m) async {
//     if (!_initialised) await initialize();

//     final title = m.notification?.title ?? 'New notification';
//     final body = m.notification?.body ?? '';

//     const channel = AndroidNotificationChannel(
//       'high_importance_channel',
//       'High Importance Notifications',
//       description: 'Channel for important notifications',
//       importance: Importance.high,
//     );

//     final bigText = BigTextStyleInformation(
//       body,
//       contentTitle: '<b>$title</b>',
//       htmlFormatContentTitle: true,
//       summaryText: body,
//     );

//     await _fln.show(
//       DateTime.now().millisecondsSinceEpoch ~/ 1000,
//       title,
//       body,
//       NotificationDetails(
//         android: AndroidNotificationDetails(
//           channel.id,
//           channel.name,
//           channelDescription: channel.description,
//           importance: Importance.high,
//           styleInformation: bigText,
//         ),
//         iOS: const DarwinNotificationDetails(presentSound: true),
//       ),
//       payload: jsonEncode(m.data),
//     );
//   }

//   // ──────────────────────────────────────────────────────────────
//   // TAP HANDLERS
//   // ──────────────────────────────────────────────────────────────
//   void _onTap(NotificationResponse r) => _routeFromPayload(r.payload);

//   Future<void> _routeFromPayload(String? payload) async {
//     if (payload == null) return;
//     final data = jsonDecode(payload) as Map<String, dynamic>;
//     log.d('🔔 Tapped → $data');
//   }

//   // ──────────────────────────────────────────────────────────────
//   // PERMISSIONS / TOKEN
//   // ──────────────────────────────────────────────────────────────
//   // app_startup.dart  → inside NotificationsController
//   Future<void> getToken() async {
//     const topic = 'soulswipe';
//     try {
//       final fm = FirebaseMessaging.instance;

//       // Ensure permission (especially iOS)
//       await fm.requestPermission(alert: true, badge: true, sound: true);

//       // Always get the FCM token (works on both Android & iOS)
//       final token = await fm.getToken();
//       HiveStorage.fcmToken = token ?? '';

//       // Optional: subscribe to a topic for broadcast
//       if (token != null) {
//         await fm.subscribeToTopic(topic);
//       }

//       log.d("FCM TOKEN: ${HiveStorage.fcmToken}");
//     } catch (e, s) {
//       LoggerService.logError(
//         error: e,
//         stackTrace: s,
//         reason: 'FCM token fetch failed',
//       );
//     }
//   }

//   void _setupInteractMessages() async {
//     final initial = await FirebaseMessaging.instance.getInitialMessage();
//     if (initial != null) _routeFromPayload(jsonEncode(initial.data));

//     FirebaseMessaging.onMessage.listen(messageHandler);
//     FirebaseMessaging.onMessageOpenedApp.listen(
//       (m) => _routeFromPayload(jsonEncode(m.data)),
//     );
//   }

//   // ──────────────────────────────────────────────────────────────
//   // OPTIONAL LOCAL-ONLY NOTIFICATION
//   // ──────────────────────────────────────────────────────────────
//   Future<void> createLocalNotification({
//     required String title,
//     required String body,
//   }) async {
//     if (!_initialised) await initialize();

//     const channel = AndroidNotificationChannel(
//       'local_notifications',
//       'Local notifications',
//       description: 'Channel for local notifications',
//       importance: Importance.high,
//     );

//     final bigText = BigTextStyleInformation(
//       body,
//       contentTitle: '<b>$title</b>',
//       htmlFormatContentTitle: true,
//       summaryText: body,
//     );

//     await _fln.show(
//       Random().nextInt(1000),
//       title.toTitleCase,
//       body.toCapitalized,
//       NotificationDetails(
//         android: AndroidNotificationDetails(
//           channel.id,
//           channel.name,
//           channelDescription: channel.description,
//           importance: Importance.high,
//           styleInformation: bigText,
//         ),
//         iOS: const DarwinNotificationDetails(
//           presentSound: true,
//           presentAlert: true,
//           presentBadge: true,
//         ),
//       ),
//     );
//   }

//   // Helpers (download logo / files) omitted for brevity – copy from your original file if still needed.
// }

// // ───────────────────────────────────────────────────────────────────────────
// // BACKGROUND / TERMINATED ISOLATE CALLBACKS  (must stay top-level)
// // ───────────────────────────────────────────────────────────────────────────

// @pragma('vm:entry-point')
// Future<void> notificationTapBackground(NotificationResponse r) async {
//   await configureFirebaseForIsolate();
//   await NotificationsController()._routeFromPayload(r.payload);
// }

// @pragma('vm:entry-point')
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage m) async {
//   await configureFirebaseForIsolate();
//   await NotificationsController().messageHandler(m);
// }

// @pragma('vm:entry-point')
// Future<void> _firebaseMessagingBg(RemoteMessage m) =>
//     NotificationsController().messageHandler(m);

// Future<void> configureFirebaseForIsolate() async {
//   if (Firebase.apps.isEmpty) {
//     await Firebase.initializeApp(
//       name: 'soulswipe',
//       options: DefaultFirebaseOptions.currentPlatform,
//     );
//   }
//   await AppInitializer.initialize();
//   await NotificationsController().initialize();
// }

// class NotificationService {
//   static final NotificationService _instance = NotificationService._internal();

//   factory NotificationService() {
//     return _instance;
//   }

//   late final FlutterLocalNotificationsPlugin _localNotifications;
//   late final FirebaseMessaging _firebaseMessaging;

//   NotificationService._internal() {
//     _localNotifications = FlutterLocalNotificationsPlugin();
//     _firebaseMessaging = FirebaseMessaging.instance;
//     initializeNotifications();
//   }

//   Future<void> initializeNotifications() async {
//     FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

//     await _firebaseMessaging.requestPermission(
//         alert: true, badge: true, sound: true);

//     // Initialize local notifications
//     const androidSettings =
//         AndroidInitializationSettings('@mipmap/ic_launcher');
//     const iosSettings = DarwinInitializationSettings(
//       requestSoundPermission: true,
//       requestBadgePermission: true,
//       requestAlertPermission: true,
//     );

//     await _localNotifications.initialize(
//       const InitializationSettings(
//         android: androidSettings,
//         iOS: iosSettings,
//       ),
//       onDidReceiveNotificationResponse: _handleNotificationTap,
//     );

//     FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
//     FirebaseMessaging.onMessageOpenedApp
//         .listen(_handleNotificationTapBackground);
//   }

//   void _handleNotificationTap(NotificationResponse response) {
//     log.d('Notification tapped: ${response.payload}');
//   }

//   void _handleNotificationTapBackground(RemoteMessage message) {
//     log.d('Background notification tapped: ${message.messageId}');
//   }

//   Future<void> _handleForegroundMessage(RemoteMessage message) async {
//     log.d('Received foreground message: ${message.messageId}');

//     await _showLocalNotification(
//       title: message.notification?.title ?? 'New Message',
//       body: message.notification?.body ?? '',
//       payload: message.data.toString(),
//     );
//   }

//   Future<void> _showLocalNotification({
//     required String title,
//     required String body,
//     String? payload,
//   }) async {
//     const androidDetails = AndroidNotificationDetails(
//       'default_channel',
//       'Default Channel',
//       importance: Importance.max,
//       priority: Priority.high,
//     );

//     const iosDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: true,
//       presentSound: true,
//     );

//     await _localNotifications.show(
//       DateTime.now().millisecond,
//       title,
//       body,
//       const NotificationDetails(
//         android: androidDetails,
//         iOS: iosDetails,
//       ),
//       payload: payload,
//     );
//   }

//   Future<String?> getFCMToken() async {
//     return await _firebaseMessaging.getToken();
//   }
// }
