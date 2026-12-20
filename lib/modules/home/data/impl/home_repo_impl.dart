import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/cores/services/api_response.dart';
import 'package:swipe/cores/services/api_service.dart';
import 'package:swipe/modules/home/data/repo/home_repository.dart';

final homeRepoProvider = Provider<HomeRepositoryImpl>((ref) {
  return HomeRepositoryImpl(apiService: ref.read(apiServiceProvider));
});

class HomeRepositoryImpl implements HomeRepository {
  final ApiService apiService;
  const HomeRepositoryImpl({required this.apiService});

  // POST /like
  @override
  Future<ApiResponse> like({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.likeEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> fetchHomeFeed({
    required Map<String, dynamic> queryParameter,
  }) {
    return apiService.getData(
      Endpoints.homeFeedEndpoint,
      hasHeader: true,
      queryParameters: queryParameter,
    );
  }
}
