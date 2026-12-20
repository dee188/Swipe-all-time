// events_repo_impl.dart
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/cores/services/api_response.dart';
import 'package:swipe/cores/services/api_service.dart';
import 'package:swipe/modules/events/data/repo/events_repository.dart';

final eventsRepoProvider = Provider<EventsRepositoryImpl>((ref) {
  return EventsRepositoryImpl(apiService: ref.read(apiServiceProvider));
});

class EventsRepositoryImpl implements EventsRepository {
  final ApiService apiService;
  const EventsRepositoryImpl({required this.apiService});

  @override
  Future<ApiResponse> fetchEvents({
    required Map<String, dynamic> queryParameter,
  }) {
    return apiService.getData(
      Endpoints.eventsEndpoint,
      hasHeader: true,
      queryParameters: queryParameter,
    );
  }

  @override
  Future<ApiResponse> createEvent({required Map<String, dynamic> body}) {
    return apiService.postData(
      Endpoints.eventsEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updateEvent({required Map<String, dynamic> body}) {
    return apiService.patchData(
      Endpoints.eventsEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> deleteEvent({required Map<String, dynamic> body}) {
    return apiService.deleteData(
      Endpoints.eventsEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> joinEvent({required Map<String, dynamic> body}) {
    return apiService.postData(
      Endpoints.joinEvents, // if you use same endpoint, point to eventsEndpoint
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> fetchEventMembers({
    required Map<String, dynamic> queryParameter,
  }) {
    return apiService.getData(
      Endpoints.eventsMembers,
      hasHeader: true,
      queryParameters: queryParameter,
    );
  }

  @override
  Future<ApiResponse> fetchCalendar({
    required Map<String, dynamic> queryParameter,
  }) {
    return apiService.getData(
      Endpoints.eventsCalender,
      hasHeader: true,
      queryParameters: queryParameter,
    );
  }
}
