// ───────────────────────── LOCAL UI STATE ─────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart' show XFile;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/custom_dialog.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/events/data/model/event_model_res.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/event_dialog_action_box.dart';

class EventStateInfo {
  final String eventType;
  final String eventCurrency;
  final String? eventCategory;
  final XFile? pickedBanner;
  final EventInfo? currentEventInfo;
  final bool loadingEventDetails;

  const EventStateInfo({
    this.eventType = "Free",
    this.eventCurrency = "USD",
    this.eventCategory,
    this.pickedBanner,
    this.currentEventInfo,
    this.loadingEventDetails = false,
  });

  EventStateInfo copyWith({
    String? eventType,
    String? eventCurrency,
    String? eventCategory,
    XFile? pickedBanner,
    EventInfo? currentEventInfo,
    bool? loadingEventDetails,
  }) {
    log.d("Picked banner: $pickedBanner");
    return EventStateInfo(
      eventType: eventType ?? this.eventType,
      eventCurrency: eventCurrency ?? this.eventCurrency,
      eventCategory: eventCategory ?? this.eventCategory,
      pickedBanner: pickedBanner ?? this.pickedBanner,
      currentEventInfo: currentEventInfo ?? this.currentEventInfo,
      loadingEventDetails: loadingEventDetails ?? this.loadingEventDetails,
    );
  }
}

class EventLocalNotifier extends StateNotifier<EventStateInfo> {
  final Ref ref;
  EventLocalNotifier(this.ref) : super(const EventStateInfo());

  void updateState(Map<String, dynamic> patch) {
    state = state.copyWith(
      eventType: patch['eventType'] as String?,
      eventCurrency: patch['eventCurrency'] as String?,
      eventCategory: patch['eventCategory'] as String?,
      pickedBanner: patch['pickedBanner'] as XFile?,
      currentEventInfo: patch['currentEvent'] as EventInfo?,
      loadingEventDetails: patch['loadingEventDetails'] as bool?,
    );
  }

  void setCurrentEvent(EventInfo info) {
    state = state.copyWith(currentEventInfo: info);
  }

  /// Simple delegate so UI compiles; replace with real payload + server call.
  Future<void> createEvent() async {
    ToastNotification.showSimpleNotification(title: "Submitting event…");
  }

  void openActions(BuildContext context) {
    showCustomDialog(context, child: EventDialogActionsBox());
  }
}

final eventLocalProvider =
    StateNotifierProvider<EventLocalNotifier, EventStateInfo>((ref) {
  return EventLocalNotifier(ref);
});
