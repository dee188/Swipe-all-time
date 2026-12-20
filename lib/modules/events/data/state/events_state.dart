import 'package:swipe/cores/services/api_response.dart';
import 'package:swipe/modules/events/data/model/event_calender_res.dart';
import 'package:swipe/modules/events/data/model/event_members_res.dart';
import 'package:swipe/modules/events/data/model/event_model_res.dart';
import 'package:swipe/modules/events/data/model/event_req_model.dart';

class EventsViewState {
  final bool isLoading;
  final bool isJoining;
  final bool isDeleting;
  final bool isUpdating;
  final bool isCreating;
  final bool isFetchingMembers;
  final bool isFetchingCalendar;
  final bool haveFetchingError;
  final bool isPreviewing;

  final String? errorMessage;
  final ApiResponse? responseModel;

  final EventsModel? events;
  final List<EventInfo> list;
  final int? activeEvent;
  final List<MembersList> members;
  final List<CalenderList> calendar;

  final EventRequestModel? activeEventRequestModel;

  final String? selectedEventType;
  final String? selectedCurrency;

  final double? selectedDistance;
  final DateTime? selectedStartDate;
  final DateTime? selectedEndDate;

  final DateTime? lastUpdatedAt;

  const EventsViewState({
    this.isLoading = false,
    this.isJoining = false,
    this.isDeleting = false,
    this.isUpdating = false,
    this.isCreating = false,
    this.isFetchingMembers = false,
    this.isFetchingCalendar = false,
    this.haveFetchingError = false,
    this.isPreviewing = false,
    this.errorMessage,
    this.responseModel,
    this.events,
    this.list = const [],
    this.activeEvent,
    this.members = const [],
    this.calendar = const [],
    this.activeEventRequestModel,
    this.selectedEventType,
    this.selectedCurrency,
    this.selectedDistance,
    this.selectedStartDate,
    this.selectedEndDate,
    this.lastUpdatedAt,
  });

  EventsViewState copyWith({
    bool? isLoading,
    bool? isJoining,
    bool? isDeleting,
    bool? isUpdating,
    bool? isCreating,
    bool? isFetchingMembers,
    bool? isFetchingCalendar,
    bool? haveFetchingError,
    bool? isPreviewing,
    String? errorMessage,
    ApiResponse? responseModel,
    EventsModel? events,
    List<EventInfo>? list,
    int? activeEvent,
    List<MembersList>? members,
    List<CalenderList>? calendar,
    EventRequestModel? activeEventRequestModel,
    String? selectedEventType,
    String? selectedCurrency,
    double? selectedDistance,
    DateTime? selectedStartDate,
    DateTime? selectedEndDate,
    DateTime? lastUpdatedAt,
  }) {
    return EventsViewState(
      isLoading: isLoading ?? this.isLoading,
      isJoining: isJoining ?? this.isJoining,
      isDeleting: isDeleting ?? this.isDeleting,
      isUpdating: isUpdating ?? this.isUpdating,
      isCreating: isCreating ?? this.isCreating,
      isFetchingMembers: isFetchingMembers ?? this.isFetchingMembers,
      isFetchingCalendar: isFetchingCalendar ?? this.isFetchingCalendar,
      haveFetchingError: haveFetchingError ?? this.haveFetchingError,
      isPreviewing: isPreviewing ?? this.isPreviewing,
      errorMessage: errorMessage ?? this.errorMessage,
      responseModel: responseModel ?? this.responseModel,
      events: events ?? this.events,
      list: list ?? this.list,
      activeEvent: activeEvent ?? this.activeEvent,
      members: members ?? this.members,
      calendar: calendar ?? this.calendar,
      activeEventRequestModel:
          activeEventRequestModel ?? this.activeEventRequestModel,
      selectedEventType: selectedEventType ?? this.selectedEventType,
      selectedCurrency: selectedCurrency ?? this.selectedCurrency,
      selectedDistance: selectedDistance ?? this.selectedDistance,
      selectedStartDate: selectedStartDate ?? this.selectedStartDate,
      selectedEndDate: selectedEndDate ?? this.selectedEndDate,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
    );
  }

  EventsViewState clearEventRequest() {
    return copyWith(
      activeEventRequestModel: null,
      selectedEventType: null,
      selectedCurrency: null,
      lastUpdatedAt: DateTime.now(),
    );
  }
}
