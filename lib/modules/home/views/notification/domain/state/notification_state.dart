import 'package:swipe/cores/services/api_response.dart';
import 'package:swipe/modules/home/views/notification/data/model/notification_model_res.dart';

class NotificationsViewState {
  // --- VM/network flags ---
  final bool isLoading;
  final bool isUpdating;

  // --- VM/network data ---
  final String? errorMessage;
  final ApiResponse? responseModel;
  final NotificationModel? notifications;

  const NotificationsViewState({
    this.isLoading = false,
    this.isUpdating = false,
    this.errorMessage,
    this.responseModel,
    this.notifications,
  });

  NotificationsViewState copyWith({
    bool? isLoading,
    bool? isUpdating,
    String? errorMessage,
    ApiResponse? responseModel,
    NotificationModel? notifications,
  }) {
    return NotificationsViewState(
      isLoading: isLoading ?? this.isLoading,
      isUpdating: isUpdating ?? this.isUpdating,
      errorMessage: errorMessage ?? this.errorMessage,
      responseModel: responseModel ?? this.responseModel,
      notifications: notifications ?? this.notifications,
    );
  }
}
