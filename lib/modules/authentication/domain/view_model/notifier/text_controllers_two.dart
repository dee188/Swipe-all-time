import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// State is a Map of [key -> TextEditingController]
class TextControllersNotifier
    extends StateNotifier<Map<String, TextEditingController>> {
  TextControllersNotifier() : super({});

  /// Initialize a controller for a key if it doesn't already exist.
  void initializeTextController(String key) {
    if (!state.containsKey(key)) {
      final controller = TextEditingController();
      // Schedule mutation AFTER provider build to avoid Riverpod error.
      Future.microtask(() {
        state = {...state, key: controller};
      });
    }
  }

  /// Get a controller (initializes it if needed)
  TextEditingController getTextController(String key) {
    if (state.containsKey(key)) {
      return state[key]!;
    }
    final controller = TextEditingController();
    Future.microtask(() {
      state = {...state, key: controller};
    });
    return controller;
  }

  /// Dispose all controllers when provider is destroyed
  @override
  void dispose() {
    for (final controller in state.values) {
      controller.dispose();
    }
    super.dispose();
  }
}

final textControllersProviderTwo = StateNotifierProvider<
    TextControllersNotifier, Map<String, TextEditingController>>(
  (ref) => TextControllersNotifier(),
);
