import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/phone_verify.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';

class SplashScreen extends HookConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(
      () {
        Future.microtask(() {
          ref.read(phoneVerificationProvider.notifier).authenticateUser();
          ref.read(textControllersProvider.notifier).initializeStartups();
        });
        return null;
      },
      [],
    );
    return Scaffold(
      body: AnimatedPageLoader(),
    );
  }
}
