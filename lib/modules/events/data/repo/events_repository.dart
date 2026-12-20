import 'package:swipe/cores/services/api_response.dart';

abstract class EventsRepository {
  Future<ApiResponse> fetchEvents({
    required Map<String, dynamic> queryParameter,
  });
  Future<ApiResponse> createEvent({
    required Map<String, dynamic> body,
  });
  Future<ApiResponse> updateEvent({
    required Map<String, dynamic> body,
  });
  Future<ApiResponse> deleteEvent({
    required Map<String, dynamic> body,
  });
  Future<ApiResponse> joinEvent({
    required Map<String, dynamic> body,
  });
  Future<ApiResponse> fetchEventMembers({
    required Map<String, dynamic> queryParameter,
  });
  Future<ApiResponse> fetchCalendar({
    required Map<String, dynamic> queryParameter,
  });
}
