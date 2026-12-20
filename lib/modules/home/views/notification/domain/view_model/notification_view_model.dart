import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/home/views/notification/data/impl/notification_repo_impl.dart';
import 'package:swipe/modules/home/views/notification/data/model/notification_model_res.dart';
import 'package:swipe/modules/home/views/notification/domain/state/notification_state.dart';

final notificationViewModelProvider =
    NotifierProvider<NotificationsViewModel, NotificationsViewState>(
        NotificationsViewModel.new);

class NotificationsViewModel extends Notifier<NotificationsViewState> {
  late final NotificationsRepositoryImpl _repo;

  @override
  NotificationsViewState build() {
    _repo = ref.read(notificationRepoProvider);
    return const NotificationsViewState();
  }

  void _setError(String message) =>
      state = state.copyWith(errorMessage: message);

  // In your Notifications ViewModel / Notifier
  Future<void> fetchNotifications() async {
    state = state.copyWith(isLoading: false);
    try {
      final queryParameter = <String, dynamic>{
        "userId": HiveStorage.userId,
      };

      final res =
          await _repo.fetchNotifications(queryParameter: queryParameter);

      if (res.isSuccessful && res.data != null) {
        final notificationModel =
            NotificationModel.fromJson(res.data as Map<String, dynamic>);
        state = state.copyWith(
          notifications: notificationModel,
          errorMessage: null,
        );
      } else {
        _setError(res.message ?? "Failed to fetch notifications");
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'Failed to fetch notifications',
      );
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> updateNotification({required String notificationId}) async {
    state = state.copyWith(isUpdating: true);
    try {
      final body = {
        "userId": HiveStorage.userId,
        "notificationId": notificationId,
      };
      final res = await _repo.updateNotification(body: body);
      if (res.isSuccessful && res.data != null) {
        state = state.copyWith(responseModel: res);
        fetchNotifications();
      } else {
        _setError(res.message ?? "Failed to update notification");
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'Failed to update notification',
      );
    } finally {
      state = state.copyWith(isUpdating: false);
    }
  }
}
