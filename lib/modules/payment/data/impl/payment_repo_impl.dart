import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/cores/services/api_response.dart';
import 'package:swipe/cores/services/api_service.dart';
import 'package:swipe/modules/payment/data/repo/payment_repository.dart';

final paymentRepoProvider = Provider<PaymentRepositoryImpl>((ref) {
  return PaymentRepositoryImpl(apiService: ref.read(apiServiceProvider));
});

class PaymentRepositoryImpl implements PaymentRepository {
  final ApiService apiService;
  const PaymentRepositoryImpl({
    required this.apiService,
  });

  // ————————————————————— Payment —————————————————————
  @override
  Future<ApiResponse> getWallet() {
    return apiService.getData(
      Endpoints.getWallet,
      hasHeader: true,
    );
  }

  @override
  Future<ApiResponse> stripePayment({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.stripeEndpoint,
      body: body,
      hasHeader: true,
    );
  }

  @override
  Future<ApiResponse> paymentTrigger({
    required Map<String, dynamic> body,
  }) {
    return apiService.stripePostData(
      Endpoints.tiggerEndpoint,
      body: body,
    );
  }
}
