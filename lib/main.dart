import 'dart:io';

import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/utils/config_reader.dart';
import 'package:swipe/firebase_init.dart';
import 'package:swipe/modules/realtime/notifiers/realtime_controller.dart';
import 'package:swipe/swipe.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ConfigReader.initialize();

  // Initialize the app
  await AppInitializer.initialize();
  configureFirebaseForIsolate();

  // --- Stripe Keys ---

  final publishableKey = ConfigReader.get<String>("stripe_live");
  Stripe.publishableKey = publishableKey!;
  Stripe.merchantIdentifier = "merchant.com.jidnations.swipe";
  await Stripe.instance.applySettings();
  HttpOverrides.global = MyHttpOverrides();
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => SwipeWrapper(),
    ),
  );
  FlutterNativeSplash.remove();
}

class SwipeWrapper extends StatefulWidget {
  const SwipeWrapper({super.key});

  @override
  State<SwipeWrapper> createState() => _SwipeWrapperState();

  static void restartApp(BuildContext context) {
    final state = context.findAncestorStateOfType<_SwipeWrapperState>();
    state?.restart();
  }
}

class _SwipeWrapperState extends State<SwipeWrapper> {
  Key _key = UniqueKey();

  void restart() {
    setState(() {
      _key = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      key: _key,
      child: HookConsumer(
        builder: (context, ref, _) {
          useEffect(() {
            AppWriteRealtimeController.init(ref);
            return null;
          }, []);

          return GestureDetector(
            behavior: Platform.isIOS
                ? HitTestBehavior.opaque
                : HitTestBehavior.translucent,
            onTap: () {
              final currentFocus = FocusScope.of(context);
              if (!currentFocus.hasPrimaryFocus &&
                  currentFocus.focusedChild != null) {
                currentFocus.unfocus(); // dismiss keyboard
              }
            },
            child: Swipe(),
          );
        },
      ),
    );
  }
}

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}
