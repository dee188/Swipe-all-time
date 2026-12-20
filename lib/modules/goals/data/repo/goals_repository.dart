import 'package:swipe/cores/services/api_response.dart';

abstract class GoalsRepository {
  Future<ApiResponse> fetchGoalById({
    required String goalId,
  });

  Future<ApiResponse> fetchGoals({
    required Map<String, dynamic> queryParameter,
  });

  Future<ApiResponse> createGoal({
    required Map<String, dynamic> body,
  });

  Future<ApiResponse> updateGoal({
    required Map<String, dynamic> body,
  });

  Future<ApiResponse> deleteGoal({
    required Map<String, dynamic> body,
  });

  Future<ApiResponse> joinGoal({
    required Map<String, dynamic> body,
  });

  Future<ApiResponse> fetchGoalMembers({
    required Map<String, dynamic> queryParameter,
  });
}
