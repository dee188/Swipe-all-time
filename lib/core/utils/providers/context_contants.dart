import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final globalBuildContextProvider = StateProvider<BuildContext?>(
  (ref) => null,
);

class OnButtonClickedEventsNotifier
    extends StateNotifier<OnButtonClickedEvents> {
  OnButtonClickedEventsNotifier()
      : super(OnButtonClickedEvents(buttonActionType: {}));

  void updateState(Map<String, String> data) {
    Map<String, String> currentData = Map.from(state.buttonActionType);
    for (String key in data.keys) {
      if (currentData.containsKey(key) && data[key]!.isEmpty) {
        currentData.remove(key);
      } else {
        currentData[key] = data[key]!;
      }
    }
    state = state.copyWith(
      buttonActions: currentData,
    );
  }
}

final buttonEventsHelperProvider =
    StateNotifierProvider<OnButtonClickedEventsNotifier, OnButtonClickedEvents>(
  (
    _,
  ) =>
      OnButtonClickedEventsNotifier(),
);

class OnButtonClickedEvents {
  final Map<String, String> buttonActionType;

  OnButtonClickedEvents({
    required this.buttonActionType,
  });

  OnButtonClickedEvents copyWith({Map<String, String>? buttonActions}) {
    return OnButtonClickedEvents(
      buttonActionType: buttonActions ?? buttonActionType,
    );
  }
}
