import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';

final textControllersProvider = StateNotifierProvider<TextControllersNotifier,
    Map<String, TextEditingController>>(
  (ref) => TextControllersNotifier(),
);

class TextControllersNotifier
    extends StateNotifier<Map<String, TextEditingController>> {
  TextControllersNotifier() : super({});

  void initializeTextController(List<String> controllerNames) {
    for (final controllerName in controllerNames) {
      if (!state.containsKey(controllerName)) {
        state = {
          ...state,
          controllerName: TextEditingController(),
        };
      } else {
        state[controllerName]!.clear();
      }
    }
  }

  TextEditingController getTextController(String controllerName) {
    if (!state.containsKey(controllerName)) {
      initializeTextController([controllerName]);
    }
    return state[controllerName]!;
  }

  bool removeController(String controllerName) {
    if (state.containsKey(controllerName)) {
      state.remove(controllerName);
      return true;
    }
    return false;
  }

  @override
  void dispose() {
    for (final controller in state.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void clearControllers(List<String> textControllers) {
    for (final controllerName in textControllers) {
      if (state.containsKey(controllerName)) {
        state[controllerName]!.clear();
      }
    }
  }

  void initializeStartups() {
    initializeTextController([
      TextControllerStrings.phoneNumber,
      TextControllerStrings.password,
      TextControllerStrings.confirmPassword,
      TextControllerStrings.x,
      TextControllerStrings.instagram,
      TextControllerStrings.facebook,
      TextControllerStrings.portfolio,
      TextControllerStrings.email,
      TextControllerStrings.fullName,
      TextControllerStrings.occupation,
      TextControllerStrings.bio,
      TextControllerStrings.otherEducation,
    ]);
  }
}
