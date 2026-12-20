import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/location/services/location_service.dart';
import 'package:swipe/core/location/services/location_service_impl.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers_two.dart';
import 'package:swipe/modules/authentication/domain/view_model/upload_provider.dart';
import 'package:swipe/modules/events/data/event_view_model.dart';
import 'package:swipe/modules/events/data/model/event_members_res.dart';
import 'package:swipe/modules/events/data/model/event_model_res.dart';
import 'package:swipe/modules/events/data/model/event_req_model.dart';
import 'package:swipe/modules/events/data/state/events_state.dart';
import 'package:swipe/modules/events/presentation/event_main/view_model/event_notifier.dart';
import 'package:swipe/modules/events/view_model.dart/create_event_validator.dart';

final serverEventsProvider =
    StateNotifierProvider<EventsNotifier, EventsViewState>(
  (ref) => EventsNotifier(ref, ref.read(locationServiceProvider)),
);

class EventsNotifier extends StateNotifier<EventsViewState> {
  final ILocationService locationService;
  final Ref ref;

  EventsNotifier(this.ref, this.locationService)
      : super(const EventsViewState()) {
    // Safe: defer execution until after initialization
    Future.microtask(() => refreshEvents(showLoader: true));
  }

  /// Initializes event creation state and controllers safely.
  void initializeEventData() {
    state = state.clearEventRequest();

    final textRef = ref.read(textControllersProviderTwo.notifier);
    [
      TextControllerStrings.eventName,
      TextControllerStrings.eventDescription,
      TextControllerStrings.location,
      TextControllerStrings.eventDate,
      TextControllerStrings.eventTime,
      TextControllerStrings.eventDuration,
      TextControllerStrings.eventMaxParticipant,
      TextControllerStrings.eventRequiredItems,
      TextControllerStrings.locationPostalCode,
      TextControllerStrings.eventPrice,
    ].forEach(textRef.initializeTextController);
  }

  // ───────────────────────── LOAD / REFRESH ─────────────────────────

  Future<void> refreshEvents({bool showLoader = false}) async {
    state = state.copyWith(isLoading: showLoader);
    await _fetchUpcoming(showLoader: showLoader);
    state = state.copyWith(isLoading: false);
  }

  void updateDraftEvent(EventRequestModel event) {
    state = state.copyWith(activeEventRequestModel: event);
    Future.microtask(() {
      ref.invalidate(createEventValidatorProvider);
    });
  }

  void setActiveEvent(EventRequestModel event) {
    state = state.copyWith(
      activeEventRequestModel: event,
      lastUpdatedAt: DateTime.now(),
    );
  }

  Future<void> _fetchUpcoming({required bool showLoader}) async {
    try {
      if (showLoader) {
        state = state.copyWith(isFetchingCalendar: true);
      }
      await ref.read(eventsViewModelProvider.notifier).fetchEvents();

      final vm = ref.read(eventsViewModelProvider);
      final parsed = _asEventsModel(vm.events);
      state = state.copyWith(events: parsed, list: parsed?.documents ?? []);

      await getJoinedList();
    } catch (e, s) {
      log.e("Error fetching upcoming events: $e", stackTrace: s);
    } finally {
      state = state.copyWith(isFetchingCalendar: false);
    }
  }

  // ───────────────────────── MUTATIONS ─────────────────────────

  Future<bool> createEvent(Map<String, dynamic> payload) async {
    try {
      final model = state.activeEventRequestModel;

      if ((model?.image ?? '').isEmpty) {
        ToastNotification.showSimpleNotification(
          title: "Please select an event banner image.",
        );
        return false;
      }

      final filePath = model!.image!;
      final file = File(filePath);
      if (!file.existsSync()) {
        ToastNotification.showSimpleNotification(
          title: "Selected image not found. Please reselect an image.",
        );
        return false;
      }

      final xFiles = [XFile(file.absolute.path)];

      final uploadedFileInfo =
          await ref.read(uploadProvider.notifier).uploadToAppWrite(
                files: xFiles,
                bucketId: ApiConstants.eventBucketId,
              );

      if (uploadedFileInfo == null || uploadedFileInfo.isEmpty) {
        ToastNotification.showSimpleNotification(
          title: "Failed to upload event banner. Please try again.",
        );
        return false;
      }

      log.d('FILE RES: $uploadedFileInfo');
      payload['image'] = uploadedFileInfo['\$id'];
      final vm = ref.read(eventsViewModelProvider.notifier);
      final success = await vm.createEvent(payload);

      if (success) {
        Get.close(1);
        ToastNotification.showSimpleNotification(
          title: "Event created successfully",
        );
        await refreshEvents();
        return true;
      } else {
        final error = ref.read(eventsViewModelProvider).errorMessage;
        ToastNotification.showSimpleNotification(
          title: error ?? "Event creation failed",
        );
        return false;
      }
    } catch (e, s) {
      log.e("Event creation error: $e", stackTrace: s);
      ToastNotification.showSimpleNotification(
        title: "Unexpected error: ${e.toString()}",
      );
      return false;
    }
  }

  Future<bool> updateEvent(Map<String, dynamic> payload) async {
    try {
      final model = state.activeEventRequestModel;

      if ((model?.image ?? '').isEmpty) {
        ToastNotification.showSimpleNotification(
          title: "Please select an event banner image.",
        );
        return false;
      }

      final filePath = model!.image!;
      final file = File(filePath);
      if (!file.existsSync()) {
        ToastNotification.showSimpleNotification(
          title: "Selected image not found. Please reselect an image.",
        );
        return false;
      }

      final xFiles = [XFile(file.absolute.path)];

      final uploadedFileInfo =
          await ref.read(uploadProvider.notifier).uploadToAppWrite(
                files: xFiles,
                bucketId: ApiConstants.eventBucketId,
              );

      if (uploadedFileInfo == null || uploadedFileInfo.isEmpty) {
        ToastNotification.showSimpleNotification(
          title: "Failed to upload event banner. Please try again.",
        );
        return false;
      }

      log.d('FILE RES: $uploadedFileInfo');
      payload['image'] = uploadedFileInfo['\$id'];
      final vm = ref.read(eventsViewModelProvider.notifier);
      final success = await vm.updateEvent(payload);

      if (success) {
        Get.close(1);
        ToastNotification.showSimpleNotification(
          title: "Event Updated successfully",
        );
        await refreshEvents();
        return true;
      } else {
        final error = ref.read(eventsViewModelProvider).errorMessage;
        ToastNotification.showSimpleNotification(
          title: error ?? "Event update failed",
        );
        return false;
      }
    } catch (e) {
      log.e("Event update error: $e");
      return false;
    }
  }

  Future<bool> deleteEvent() async {
    try {
      Get.back();
      final eventId = ref.read(eventLocalProvider).currentEventInfo!.id!;
      HelperFunctions.showPageLoader(ref.read(globalBuildContextProvider)!);

      await ref
          .read(eventsViewModelProvider.notifier)
          .deleteEvent({"eventId": eventId});

      await refreshEvents();
      ToastNotification.showSimpleNotification(
        title: "Event deleted successfully",
      );
      Get.back();
      return true;
    } catch (e) {
      log.e("Event delete error: $e");
      ToastNotification.showSimpleNotification(title: "Operation failed");
      return false;
    }
  }

  Future<void> joinEvent(BuildContext context) async {
    try {
      final currentEvent = ref.read(eventLocalProvider).currentEventInfo!;
      HelperFunctions.showPageLoader(context);

      await ref.read(eventsViewModelProvider.notifier).joinEvent(
            eventId: currentEvent.id ?? '',
            attendeeId: currentEvent.userId ?? '',
            eventInfo: currentEvent,
          );

      Get.close(1);
      ToastNotification.showSimpleNotification(
        title: "Event joined successfully",
      );
      await refreshEvents();
    } catch (e) {
      log.e("Event join error: $e");
      Get.back();
    }
  }

  // ───────────────────────── FILTERS ─────────────────────────

  void updateFilterParams(Map<String, dynamic> params) {
    state = state.copyWith(
      selectedDistance: params["distance"],
      selectedStartDate: params["startDate"],
      selectedEndDate: params["endDate"],
    );
  }

  void clearFilters() {
    state = state.copyWith(
      selectedDistance: null,
      selectedStartDate: null,
      selectedEndDate: null,
    );
  }

  void openFilterRoom({bool callClose = false}) {
    final queryParams = <String, dynamic>{};

    if (state.selectedDistance != null) {
      queryParams["radius"] = state.selectedDistance;
    }
    if (state.selectedStartDate != null) {
      queryParams["startDate"] = state.selectedStartDate!.toIso8601String();
    }
    if (state.selectedEndDate != null) {
      queryParams["endDate"] = state.selectedEndDate!.toIso8601String();
    }

    if (callClose) Get.close(1);
    if (queryParams.isNotEmpty) {
      Get.toNamed(Routes.eventSearchScreen, arguments: queryParams);
    }
  }

  // ───────────────────────── MEMBERS / JOINED LIST ─────────────────────────

  Future<void> getJoinedList() async {
    _computeScheduledEvents();
  }

  Future<void> getEventAttendances(String eventId) async {
    try {
      await ref
          .read(eventsViewModelProvider.notifier)
          .fetchEventMembers(eventId: eventId);

      final vm = ref.read(eventsViewModelProvider);
      final parsed = _asJoinedList(vm.members);
      state = state.copyWith(members: parsed ?? []);
    } catch (e) {
      log.e("Error fetching event attendees: $e");
    }
  }

  void _computeScheduledEvents() {
    final joinedEvents = state.calendar;
    final dataList = <EventInfo>[
      ...state.list,
      for (final e in joinedEvents)
        EventInfo(
          id: e.eventId,
          date: e.eventDate,
          userId: e.id,
          time: e.eventTime,
          title: e.eventTitle,
        ),
    ];
    state = state.copyWith(list: dataList.toSet().toList());
  }

  // ───────────────────────── Helpers ─────────────────────────

  EventsModel? _asEventsModel(dynamic raw) {
    try {
      if (raw == null) return null;
      if (raw is EventsModel) return raw;
      if (raw is Map<String, dynamic>) return EventsModel.fromJson(raw);
      return EventsModel.fromJson(Map<String, dynamic>.from(raw as Map));
    } catch (_) {
      return null;
    }
  }

  List<MembersList>? _asJoinedList(dynamic raw) {
    try {
      if (raw is List<MembersList>) return raw;
      if (raw is List) {
        return raw
            .map((e) => MembersList.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
