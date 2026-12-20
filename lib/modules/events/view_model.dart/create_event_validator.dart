import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers_two.dart';
import 'package:swipe/modules/events/presentation/event_main/view_model/event_notifier.dart';

final createEventValidatorProvider =
    StateNotifierProvider<CreateEventValidatorController, bool>(
  (ref) {
    final controller = CreateEventValidatorController(ref);
    Future.microtask(() => controller.setupListeners());
    return controller;
  },
);

class CreateEventValidatorController extends StateNotifier<bool> {
  final Ref ref;
  List<TextEditingController> _controllers = [];

  CreateEventValidatorController(this.ref) : super(false);

  void setupListeners() {
    final textCtrlNotifier = ref.read(textControllersProviderTwo.notifier);

    final ctrls = [
      textCtrlNotifier.getTextController(TextControllerStrings.eventName),
      textCtrlNotifier
          .getTextController(TextControllerStrings.eventDescription),
      textCtrlNotifier.getTextController(TextControllerStrings.eventDate),
      textCtrlNotifier.getTextController(TextControllerStrings.eventTime),
      textCtrlNotifier.getTextController(TextControllerStrings.location),
      textCtrlNotifier
          .getTextController(TextControllerStrings.locationPostalCode),
      textCtrlNotifier.getTextController(TextControllerStrings.eventDuration),
      textCtrlNotifier
          .getTextController(TextControllerStrings.eventMaxParticipant),
      textCtrlNotifier
          .getTextController(TextControllerStrings.eventRequiredItems),
      textCtrlNotifier.getTextController(TextControllerStrings.eventPrice),
    ];

    Future.microtask(() {
      _controllers = ctrls;
      for (final controller in _controllers) {
        controller.addListener(_scheduleValidation);
      }
      _scheduleValidation();
      ref.listen(eventLocalProvider, (_, __) => _scheduleValidation());
    });
  }

  void _scheduleValidation() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateState());
  }

  void _updateState() {
    if (_controllers.isEmpty) return;
    // final eventState = ref.read(eventLocalProvider);

    final allFilled = _controllers[0].text.trim().isNotEmpty && // eventName
        _controllers[2].text.trim().isNotEmpty && // eventDate
        _controllers[4].text.trim().isNotEmpty; // location
    // final allFilled = _controllers[0].text.isNotEmpty &&
    //     _controllers[1].text.isNotEmpty &&
    //     _controllers[2].text.isNotEmpty &&
    //     _controllers[3].text.isNotEmpty &&
    //     _controllers[4].text.isNotEmpty &&
    //     _controllers[5].text.isNotEmpty &&
    //     _controllers[6].text.isNotEmpty &&
    //     _controllers[7].text.isNotEmpty &&
    //     _controllers[8].text.isNotEmpty &&
    //     ((eventState.eventType == "Paid" && _controllers[9].text.isNotEmpty) ||
    //         eventState.eventType == "Free") &&
    //     eventState.pickedBanner != null;

    if (state != allFilled) {
      state = allFilled;
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.removeListener(_scheduleValidation);
    }
    _controllers.clear();
    super.dispose();
  }
}
