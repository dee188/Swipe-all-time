import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';

final cEventOneProvider = StateNotifierProvider<EventOneNotifier, bool>((ref) {
  final controllersNotifier = ref.read(textControllersProvider.notifier);

  return EventOneNotifier(
    controllersNotifier.getTextController(TextControllerStrings.eventName),
    controllersNotifier
        .getTextController(TextControllerStrings.eventDescription),
    controllersNotifier.getTextController(TextControllerStrings.eventDate),
    controllersNotifier.getTextController(TextControllerStrings.eventTime),
    controllersNotifier.getTextController(TextControllerStrings.location),
    controllersNotifier
        .getTextController(TextControllerStrings.locationPostalCode),
  );
});

class EventOneNotifier extends StateNotifier<bool> {
  final TextEditingController name;
  final TextEditingController description;
  final TextEditingController date;
  final TextEditingController time;
  final TextEditingController location;
  final TextEditingController locationPortalCode;

  // Store listener references for clean removal
  late final VoidCallback _nameListener;
  late final VoidCallback _descriptionListener;
  late final VoidCallback _dateListener;
  late final VoidCallback _timeListener;
  late final VoidCallback _locationListener;
  late final VoidCallback _locationPortalCodeListener;

  EventOneNotifier(this.name, this.description, this.date, this.time,
      this.location, this.locationPortalCode)
      : super(false) {
    _nameListener = _update;
    _descriptionListener = _update;
    _dateListener = _update;
    _timeListener = _update;
    _locationListener = _update;
    _locationPortalCodeListener = _update;
    name.addListener(_nameListener);
    description.addListener(_descriptionListener);
    date.addListener(_dateListener);
    time.addListener(_timeListener);
    location.addListener(_locationListener);
    locationPortalCode.addListener(_locationPortalCodeListener);
    _update();
  }

  void _update() {
    if (!mounted) return;
    final newState = name.text.isNotEmpty &&
        description.text.isNotEmpty &&
        date.text.isNotEmpty &&
        time.text.isNotEmpty &&
        location.text.isNotEmpty &&
        locationPortalCode.text.isNotEmpty;
    if (state != newState) {
      state = newState;
    }
  }

  @override
  void dispose() {
    name.removeListener(_nameListener);
    description.removeListener(_descriptionListener);
    date.removeListener(_dateListener);
    time.removeListener(_timeListener);
    location.removeListener(_locationListener);
    locationPortalCode.removeListener(_locationPortalCodeListener);
    super.dispose();
  }
}
