import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/cores/services/api_response.dart';
import 'package:swipe/cores/services/api_service.dart';
import 'package:swipe/modules/home/views/notification/data/repo/notification_repository.dart';

final notificationRepoProvider = Provider<NotificationsRepositoryImpl>((ref) {
  return NotificationsRepositoryImpl(apiService: ref.read(apiServiceProvider));
});

class NotificationsRepositoryImpl implements NotificationsRepository {
  final ApiService apiService;
  const NotificationsRepositoryImpl({required this.apiService});

  @override
  Future<ApiResponse> fetchNotifications({
    required Map<String, dynamic> queryParameter,
  }) {
    return apiService.getData(
      Endpoints.notificationEndpoint,
      hasHeader: true,
      queryParameters: queryParameter,
    );
  }

  @override
  Future<ApiResponse> updateNotification({
    required Map<String, dynamic> body,
  }) {
    return apiService.patchData(
      Endpoints.notificationEndpoint,
      hasHeader: true,
      body: body,
    );
  }
}
