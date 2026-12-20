// therapists_repository_impl.dart
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/cores/services/api_response.dart';
import 'package:swipe/cores/services/api_service.dart';
import 'package:swipe/modules/profile/views/wellbeing/data/repo/therapist_repo.dart';

final therapistsRepoProvider = Provider<TherapistsRepositoryImpl>((ref) {
  return TherapistsRepositoryImpl(apiService: ref.read(apiServiceProvider));
});

class TherapistsRepositoryImpl implements TherapistsRepository {
  final ApiService apiService;
  const TherapistsRepositoryImpl({required this.apiService});

  // ——————————————————— THERAPISTS ———————————————————

  @override
  Future<ApiResponse> selfHelpLibrary() {
    return apiService.getData(
      Endpoints.selfHelpEndpoint,
      hasHeader: true,
    );
  }

  @override
  Future<ApiResponse> postTherapist({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.therapistsEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> discoverTherapists() {
    return apiService.getData(
      Endpoints.therapistsDiscover,
      hasHeader: true,
    );
  }

  @override
  Future<ApiResponse> getTherapistsData({
    required String therapistId,
  }) {
    return apiService.getData(
      Endpoints.getTherapistData.replaceFirst('therapistId', therapistId),
      hasHeader: true,
    );
  }

  @override
  Future<ApiResponse> getConsultation({
    required String therapistId,
  }) {
    return apiService.getData(
      Endpoints.therapistsConsultation.replaceFirst('therapistId', therapistId),
      hasHeader: true,
    );
  }

  @override
  Future<ApiResponse> bookTherapist({
    required Map<String, dynamic> body,
    required String therapistId,
  }) {
    return apiService.postData(
      Endpoints.bookTherapists.replaceFirst('therapistId', therapistId),
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> deleteTherapist({
    required Map<String, dynamic> queryParameters,
  }) {
    return apiService.deleteData(
      Endpoints.therapistsEndpoint,
      hasHeader: true,
      queryParameters: queryParameters,
    );
  }

  @override
  Future<ApiResponse> goLive({
    required String therapistId,
  }) {
    return apiService.patchData(
      Endpoints.therapistsGoLive.replaceFirst('therapistId', therapistId),
      hasHeader: true,
    );
  }

  @override
  Future<ApiResponse> updateTherapist({
    required String therapistId,
    required Map<String, dynamic> body,
  }) {
    return apiService.patchData(
      '${Endpoints.therapistsEndpoint}/$therapistId',
      hasHeader: true,
      body: body,
    );
  }

  // ———————————————————— OFFERS ————————————————————
  @override
  Future<ApiResponse> getOffers({
    required String therapistId,
  }) {
    return apiService.getData(
      Endpoints.offersEndpoint.replaceFirst('therapistId', therapistId),
      hasHeader: true,
    );
  }

  @override
  Future<ApiResponse> createOffers({
    required String therapistId,
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.offersEndpoint.replaceFirst('therapistId', therapistId),
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updateOffers({
    required String therapistId,
    required Map<String, dynamic> body,
  }) {
    return apiService.patchData(
      Endpoints.offersEndpoint.replaceFirst('therapistId', therapistId),
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> deleteOffers({
    required String offerId,
  }) {
    return apiService.deleteData(
      Endpoints.deleteOffer,
      hasHeader: true,
    );
  }

  // ———————————————————— AGORA ————————————————————
  @override
  Future<ApiResponse> getChatToken({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.agoraEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> getVideoToken({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.agoraEndpoint,
      hasHeader: true,
      body: body,
    );
  }
}
