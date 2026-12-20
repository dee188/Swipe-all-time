import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/goals/data/impl/goals_repo_impl.dart';
import 'package:swipe/modules/goals/data/state/goals_state.dart';
import 'package:swipe/modules/goals/domain/model/goal_req_model.dart';
import 'package:swipe/modules/goals/domain/model/goals.dart';
import 'package:swipe/modules/goals/domain/model/single_goal_model.dart';

final goalsViewModelProvider =
    NotifierProvider<GoalsViewModel, GoalsViewState>(GoalsViewModel.new);

class GoalsViewModel extends Notifier<GoalsViewState> {
  late final GoalsRepositoryImpl _repo;

  @override
  GoalsViewState build() {
    _repo = ref.read(goalsRepoProvider);
    return const GoalsViewState();
  }

  void _setLoading(bool loading) => state = state.copyWith(isLoading: loading);

  void _setError(String message) =>
      state = state.copyWith(errorMessage: message);

  Future<void> fetchGoalById({
    required String goalId,
  }) async {
    state = state.copyWith(isFetchingSingleGoal: true);
    try {
      final res = await _repo.fetchGoalById(goalId: goalId);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            SingleGoalModel.fromJson(res.data as Map<String, dynamic>);
        state = state.copyWith(singleGoal: parsed, errorMessage: null);
      } else {
        _setError(res.message ?? "Failed to fetch goal");
      }
    } catch (e, s) {
      LoggerService.logError(error: e, stackTrace: s);
      _setError("Something went wrong");
    } finally {
      state = state.copyWith(isFetchingSingleGoal: false);
    }
  }

  // In your Goals ViewModel / Notifier
  Future<void> fetchGoals({String? query}) async {
    _setLoading(true);
    try {
      final queryParameter = <String, dynamic>{
        "userId": HiveStorage.userId,
        // send only when there's a non-empty query
        if (query != null && query.trim().isNotEmpty) "query": query.trim(),
        // if your backend expects a different key, e.g. "search" or "q",
        // just change the key above to match it.
      };

      final res = await _repo.fetchGoals(queryParameter: queryParameter);

      if (res.isSuccessful && res.data != null) {
        final goalModel = GoalModel.fromJson(res.data as Map<String, dynamic>);
        state = state.copyWith(
          goals: goalModel,
          errorMessage: null,
        );
      } else {
        _setError(res.message ?? "Failed to fetch goals");
      }
    } catch (e, s) {
      LoggerService.logError(error: e, stackTrace: s);
      _setError("Something went wrong");
    } finally {
      _setLoading(false);
    }
  }

  Future<void> createGoal(GoalRequestModel model) async {
    state = state.copyWith(isCreating: true);
    try {
      final res = await _repo.createGoal(body: model.toJson());
      if (res.isSuccessful && res.data != null) {
        state = state.copyWith(responseModel: res);
        fetchGoals();
      } else {
        _setError(res.message ?? "Failed to create goal");
      }
    } catch (e, s) {
      LoggerService.logError(error: e, stackTrace: s);
    } finally {
      state = state.copyWith(isCreating: false);
    }
  }

  Future<void> updateGoal(GoalRequestModel model) async {
    state = state.copyWith(isUpdating: true);
    try {
      final res = await _repo.updateGoal(body: model.toJson());
      if (res.isSuccessful && res.data != null) {
        state = state.copyWith(responseModel: res);
        fetchGoals();
      } else {
        _setError(res.message ?? "Failed to update goal");
      }
    } catch (e, s) {
      LoggerService.logError(error: e, stackTrace: s);
    } finally {
      state = state.copyWith(isUpdating: false);
    }
  }

  Future<void> joinGoal(GoalRequestModel model) async {
    state = state.copyWith(isJoining: true);
    try {
      final res = await _repo.joinGoal(body: model.toJson());
      if (res.isSuccessful && res.data != null) {
        state = state.copyWith(responseModel: res);
      } else {
        _setError(res.message ?? "Failed to join Goal");
      }
    } catch (e, s) {
      LoggerService.logError(error: e, stackTrace: s);
    } finally {
      state = state.copyWith(isJoining: false);
    }
  }

  Future<void> deleteGoal(Map<String, dynamic> body) async {
    state = state.copyWith(isDeleting: true);
    try {
      final res = await _repo.deleteGoal(body: body);
      if (res.isSuccessful && res.data != null) {
        state = state.copyWith(responseModel: res);
        fetchGoals();
      } else {
        //
      }
    } catch (e, s) {
      LoggerService.logError(error: e, stackTrace: s);
    } finally {
      state = state.copyWith(isDeleting: false);
    }
  }

  Future<void> fetchGoalMembers({
    required String goalId,
  }) async {
    state = state.copyWith(isFetchingMembers: true);
    try {
      final queryParameter = {
        "goalId": goalId,
      };
      final res = await _repo.fetchGoalMembers(queryParameter: queryParameter);
      if (res.isSuccessful && res.data != null) {
        // final List<GoalMember> members =
        //     (res.data as List).map((e) => GoalMember.fromJson(e)).toList();
        // state = state.copyWith(members: members);
      } else {
        _setError(res.message ?? "Failed to fetch members");
      }
    } catch (e, s) {
      LoggerService.logError(error: e, stackTrace: s);
      _setError("Something went wrong");
    } finally {
      state = state.copyWith(isFetchingMembers: false);
    }
  }
}
