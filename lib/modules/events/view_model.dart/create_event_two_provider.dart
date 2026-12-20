import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/events/presentation/event_main/view_model/event_notifier.dart';

final cEventTwoProvider = StateNotifierProvider<EventTwoNotifier, bool>((ref) {
  final controllersNotifier = ref.read(textControllersProvider.notifier);
  final duration = controllersNotifier
      .getTextController(TextControllerStrings.eventDuration);
  final amount =
      controllersNotifier.getTextController(TextControllerStrings.eventPrice);
  final maxParticipant = controllersNotifier
      .getTextController(TextControllerStrings.eventMaxParticipant);
  final requiredItems = controllersNotifier
      .getTextController(TextControllerStrings.eventRequiredItems);

  final EventStateInfo dataInfo =
      ref.watch(eventLocalProvider); // watch for type & banner

  return EventTwoNotifier(
      duration, amount, maxParticipant, requiredItems, dataInfo);
});

class EventTwoNotifier extends StateNotifier<bool> {
  final TextEditingController duration;
  final TextEditingController amount;
  final TextEditingController maxParticipant;
  final TextEditingController requiredItems;
  final EventStateInfo dataInfo;

  // Store listener references for clean removal
  late final VoidCallback _durationListener;
  late final VoidCallback _amountListener;
  late final VoidCallback _maxParticipantListener;
  late final VoidCallback _requiredItemsListener;

  Timer? _debounceTimer;

  EventTwoNotifier(this.duration, this.amount, this.maxParticipant,
      this.requiredItems, this.dataInfo)
      : super(false) {
    _durationListener = _debouncedUpdate;
    _amountListener = _debouncedUpdate;
    _maxParticipantListener = _debouncedUpdate;
    _requiredItemsListener = _debouncedUpdate;
    duration.addListener(_durationListener);
    maxParticipant.addListener(_maxParticipantListener);
    requiredItems.addListener(_requiredItemsListener);
    amount.addListener(_amountListener);
    _debouncedUpdate();
  }

  void _debouncedUpdate() {
    // Debounce for 80ms to avoid excessive updates on rapid typing
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 80), _update);
  }

  void _update() {
    if (!mounted) return;
    final newState = duration.text.isNotEmpty &&
        maxParticipant.text.isNotEmpty &&
        requiredItems.text.isNotEmpty &&
        ((dataInfo.eventType == "Paid" && amount.text.isNotEmpty) ||
            dataInfo.eventType == "Free") &&
        dataInfo.pickedBanner != null;
    if (state != newState) {
      state = newState;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    duration.removeListener(_durationListener);
    maxParticipant.removeListener(_maxParticipantListener);
    requiredItems.removeListener(_requiredItemsListener);
    amount.removeListener(_amountListener);
    super.dispose();
  }
}
