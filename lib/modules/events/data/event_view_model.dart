// events_view_model.dart
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler_impl.dart';
import 'package:swipe/modules/events/data/impl/events_repo_impl.dart';
import 'package:swipe/modules/events/data/model/event_calender_res.dart';
import 'package:swipe/modules/events/data/model/event_members_res.dart';
import 'package:swipe/modules/events/data/model/event_model_res.dart';
import 'package:swipe/modules/events/data/repo/events_repository.dart';
import 'package:swipe/modules/events/data/state/events_state.dart';
import 'package:swipe/modules/events/presentation/event_main/view/event_details_screen.dart';

final eventsViewModelProvider =
    NotifierProvider<EventsViewModel, EventsViewState>(EventsViewModel.new);

class EventsViewModel extends Notifier<EventsViewState> {
  late final UIHandler uiHandler;

  @override
  EventsViewState build() {
    uiHandler = ref.read(authenticationUIHandlerProvider);
    return const EventsViewState();
  }

  EventsRepository get _repo => ref.read(eventsRepoProvider);

  void _patch(EventsViewState newState) => state = newState;
  void _error(String m) =>
      state = state.copyWith(errorMessage: m, haveFetchingError: true);

  Future<void> fetchEvents({String? query}) async {
    _patch(state.copyWith(isLoading: true, haveFetchingError: false));
    try {
      final qp = <String, dynamic>{
        "userId": HiveStorage.userId,
        if (query != null && query.trim().isNotEmpty) "query": query.trim(),
      };
      final res = await _repo.fetchEvents(queryParameter: qp);
      if (res.isSuccessful && res.data != null) {
        final parsed = EventsModel.fromJson(
          Map<String, dynamic>.from(res.data),
        );
        _patch(state.copyWith(
          events: parsed,
          list: parsed.documents ?? const [],
          errorMessage: null,
          haveFetchingError: false,
        ));
      } else {
        log.d(res.message ?? 'Failed to fetch events');
        // _error(res.message ?? "Failed to fetch events");
      }
    } catch (e, s) {
      LoggerService.logError(error: e, stackTrace: s);
      _error("Something went wrong");
    } finally {
      _patch(state.copyWith(isLoading: false));
    }
  }

  Future<bool> createEvent(Map<String, dynamic> body) async {
    _patch(state.copyWith(isCreating: true, errorMessage: null));
    try {
      final res = await _repo.createEvent(body: body);
      if (res.isSuccessful) {
        _patch(state.copyWith(responseModel: res, errorMessage: null));
        await fetchEvents();
        return true;
      } else {
        final message = res.message ?? "Failed to create event";
        _patch(state.copyWith(errorMessage: message));
        _error(message);
        return false;
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
      );
      _error("Unexpected error occurred");
      return false;
    } finally {
      _patch(state.copyWith(isCreating: false));
    }
  }

  Future<bool> updateEvent(Map<String, dynamic> body) async {
    _patch(state.copyWith(isUpdating: true));
    try {
      final res = await _repo.updateEvent(body: body);
      if (res.isSuccessful) {
        _patch(state.copyWith(responseModel: res));
        await fetchEvents();
        return true;
      } else {
        final message = res.message ?? "Failed to fetch events";
        log.d(res.message ?? "Failed to create event");
        _patch(state.copyWith(errorMessage: message));
        _error(message);
        return false;
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
      );
      return false;
    } finally {
      _patch(state.copyWith(isUpdating: false));
    }
  }

  Future<void> deleteEvent(Map<String, dynamic> body) async {
    _patch(state.copyWith(isDeleting: true));
    try {
      final res = await _repo.deleteEvent(body: body);
      if (res.isSuccessful) {
        _patch(state.copyWith(responseModel: res));
        await fetchEvents();
      } else {
        log.d('');
        _error(res.message ?? "Failed to fetch events");
      }
    } catch (e, s) {
      LoggerService.logError(error: e, stackTrace: s);
    } finally {
      _patch(state.copyWith(isDeleting: false));
    }
  }

  Future<void> joinEvent({
    required String eventId,
    required String attendeeId,
    required EventInfo eventInfo,
  }) async {
    _patch(state.copyWith(isJoining: true));
    try {
      final body = {
        "eventId": eventId,
        "attendeeId": attendeeId,
      };
      final res = await _repo.joinEvent(body: body);
      if (res.isSuccessful) {
        _patch(state.copyWith(responseModel: res));

        double eventPrice = 0.0;
        try {
          final amountStr = eventInfo.amount?.toString() ?? "0";
          eventPrice = double.tryParse(amountStr) ?? 0.0;
        } catch (_) {
          eventPrice = 0.0;
        }

        uiHandler.eventPassPayment(
          EventPlanInfoBuilder(
            eventName: eventInfo.title?.toString() ?? 'Unknown Event',
            eventPrice: eventPrice.toString(),
          ),
          eventPrice,
          eventInfo.currency ?? 'GBP',
          eventId, // productId
          eventInfo.userId ??
              HiveStorage.userId ??
              '', // receiverId (event creator)
          () {
            Get.toNamed(Routes.eventPassScreen);
          },
        );

        fetchEventMembers(eventId: eventId);
      } else {
        log.d('message');
        _error(res.message ?? "Failed to fetch events");
      }
    } catch (e, s) {
      LoggerService.logError(error: e, stackTrace: s);
    } finally {
      _patch(state.copyWith(isJoining: false));
    }
  }

  Future<void> fetchEventMembers({required String eventId}) async {
    _patch(state.copyWith(isFetchingMembers: true));
    try {
      final res =
          await _repo.fetchEventMembers(queryParameter: {"eventId": eventId});
      if (res.isSuccessful && res.data != null) {
        final parsed = EventsMembersModel.fromJson(
          Map<String, dynamic>.from(res.data),
        );
        _patch(state.copyWith(members: parsed.documents ?? const []));
      } else {
        log.d('');
        _error(res.message ?? "Failed to fetch members");
      }
    } catch (e, s) {
      LoggerService.logError(error: e, stackTrace: s);
      _error("Something went wrong");
    } finally {
      _patch(state.copyWith(isFetchingMembers: false));
    }
  }

  Future<void> fetchCalendar({required String userId}) async {
    _patch(state.copyWith(isFetchingCalendar: true));
    try {
      final res = await _repo.fetchCalendar(queryParameter: {"userId": userId});
      if (res.isSuccessful && res.data != null) {
        final parsed = EventsCalenderModel.fromJson(
          Map<String, dynamic>.from(res.data),
        );
        _patch(state.copyWith(
          calendar: parsed.documents ?? const [],
          activeEvent: parsed.total,
        ));
      } else {
        log.d('');
        _error(res.message ?? "Failed to fetch calendar");
      }
    } catch (e, s) {
      LoggerService.logError(error: e, stackTrace: s);
      _error("Something went wrong");
    } finally {
      _patch(state.copyWith(isFetchingCalendar: false));
    }
  }
}
