import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/cores/services/api_response.dart';
import 'package:swipe/cores/services/api_service.dart';
import 'package:swipe/modules/goals/data/repo/goals_repository.dart';

final goalsRepoProvider = Provider<GoalsRepositoryImpl>((ref) {
  return GoalsRepositoryImpl(apiService: ref.read(apiServiceProvider));
});

class GoalsRepositoryImpl implements GoalsRepository {
  final ApiService apiService;
  const GoalsRepositoryImpl({required this.apiService});

  @override
  Future<ApiResponse> fetchGoalById({
    required String goalId,
  }) {
    return apiService.getData(
      '${Endpoints.goalsEndpoint}/$goalId',
      hasHeader: true,
    );
  }

  @override
  Future<ApiResponse> fetchGoals({
    required Map<String, dynamic> queryParameter,
  }) {
    return apiService.getData(
      Endpoints.goalsEndpoint,
      hasHeader: true,
      queryParameters: queryParameter,
    );
  }

  @override
  Future<ApiResponse> createGoal({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.goalsEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updateGoal({
    required Map<String, dynamic> body,
  }) {
    return apiService.patchData(
      Endpoints.goalsEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> deleteGoal({
    required Map<String, dynamic> body,
  }) {
    return apiService.deleteData(
      Endpoints.goalsEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> joinGoal({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.goalsEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> fetchGoalMembers({
    required Map<String, dynamic> queryParameter,
  }) {
    return apiService.getData(
      Endpoints.goalsMembers,
      hasHeader: true,
      queryParameters: queryParameter,
    );
  }
}
