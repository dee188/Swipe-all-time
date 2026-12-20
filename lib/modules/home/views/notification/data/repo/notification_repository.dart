import 'package:swipe/cores/services/api_response.dart';

abstract class NotificationsRepository {
  Future<ApiResponse> fetchNotifications({
    required Map<String, dynamic> queryParameter,
  });

  Future<ApiResponse> updateNotification({
    required Map<String, dynamic> body,
  });
}
