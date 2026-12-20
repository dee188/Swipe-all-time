import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/core/utils/config_reader.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/cores/services/api_response.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/phone_verify.dart';

final apiServiceProvider = Provider((ref) => ApiService(ref));
final uploadProgressProvider = StateProvider<double>((ref) => 0);

class ApiService {
  Ref ref;
  ApiService(this.ref) {
    _client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          log.d(options.uri);
          log.d(
              'request: ${options.method}, path: ${options.path}, params :${options.queryParameters}');
          log.d(options.data);
          return handler.next(options);
        },
        onResponse: (response, handler) async {
          log.d(
              'All Response: ${response.realUri} ${response.statusCode} ${response.headers['authorization']}');
          log.d(response.data);

          // Extract new tokens from response headers if present
          final rawAccessToken = response.headers['authorization']?.first;
          final rawRefreshToken = response.headers['x-refresh-token']?.first;

          final newAccessToken = rawAccessToken?.replaceFirst('Bearer ', '');
          final newRefreshToken = rawRefreshToken?.replaceFirst('Bearer ', '');

          if (newAccessToken != null) {
            HiveStorage.accessToken = newAccessToken;
            log.d("Access token updated from header: $newAccessToken");
          }
          if (newRefreshToken != null) {
            HiveStorage.refreshToken = newRefreshToken;
            log.d("Refresh token updated from header: $newRefreshToken");
          }

          if (response.statusCode == 401) {
            cancelAllRequest(clearCachedData: true);
            ref.read(phoneVerificationProvider.notifier).logout();
          }
          if (response.statusCode == 419) {
            cancelAllRequest(clearCachedData: true);
          }

          return handler.next(response);
        },
        onError: (DioException e, handler) async {
          log.e(
              'error: ${e.message}, res: ${e.response?.statusCode}  data: ${e.response?.data}');
          log.d(e.response?.data);
          if (e.response?.statusCode == 419) {
            cancelAllRequest(clearCachedData: true);
            // AppRouter.router.goNamed(Routes.welcomeRoute);
          }
          return handler.next(e);
        },
      ),
    );
  }

  // CancelToken token = CancelToken();
  final Dio _client = Dio(
    BaseOptions(
      baseUrl: Endpoints.baseUrl,
      connectTimeout: const Duration(seconds: 60),
      headers: {
        'Content-Type': 'application/json',
      },
    ),
  );

  Future<ApiResponse> formData(
    String url, {
    bool hasHeader = false,
    dynamic body,
    Map<String, dynamic>? queryParameters,
    bool cancelFormerRequests = false,
    String? contentType,
    Dio? customClient,
    bool isSysToken = false,
    bool hasXAuthToken = false,
  }) async {
    try {
      Map<String, dynamic> headers = {};

      if (hasHeader) {
        headers = _buildHeaders(isSysToken: isSysToken)
            .map((key, value) => MapEntry(key.toString(), value));
      }

      // Remove Content-Type if multipart, let Dio handle it
      if (contentType == 'multipart/form-data') {
        headers.remove('Content-Type');
      }

      log.d('Headers: $headers');

      final request = await (customClient ?? _client).post(
        url,
        data: body,
        queryParameters: queryParameters?.map(
            (key, value) => MapEntry(key.toString(), value)), // safe conversion
        onSendProgress: (count, total) {
          double progress = ((count / total) * 100).floorToDouble();
          ref.read(uploadProgressProvider.notifier).state = progress;
        },
        options: Options(
          method: 'POST',
          headers: headers, // now guaranteed Map<String, dynamic>
          contentType: contentType ?? 'application/json',
          followRedirects: false,
          validateStatus: (status) => true,
        ),
      );

      return ApiResponse.response(request);
    } on DioException catch (e, s) {
      log
        ..d('Dio Exception')
        ..d(e, stackTrace: s);
      return e.toApiError();
    } on SocketException catch (e, s) {
      log
        ..d('Socket Exception')
        ..d(e, stackTrace: s);
      return ApiResponse(
        isSuccessful: false,
        message: 'Please check your internet connection or try again later',
      );
    } on Exception catch (e, s) {
      log
        ..d('Exception')
        ..d(e, stackTrace: s);
      return ApiResponse(
        isSuccessful: false,
        message: e.toString(),
      );
    }
  }

  Future<ApiResponse> stripePostData(
    String url, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    bool cancelFormerRequests = false,
    String? contentType,
    Dio? customClient,
  }) async {
    try {
      String? secretKey = ConfigReader.get<String>("stripe_sc_live");
      final headers = {
        'Authorization': 'Bearer $secretKey',
      };
      final request = await (customClient ?? _client).post(
        url,
        data: body,
        onSendProgress: (count, total) {
          double progress = ((count / total) * 100).floor().toDouble();
          ref.read(uploadProgressProvider.notifier).state = progress;
        },
        options: Options(
          method: 'POST',
          headers: headers,
          contentType: contentType ?? 'application/x-www-form-urlencoded',
          followRedirects: false,
          validateStatus: (status) => true,
        ),
      );

      return ApiResponse.response(request);
    } on DioException catch (e, s) {
      log
        ..d('Dio Exception')
        ..d(e, stackTrace: s);
      return e.toApiError();
    } on SocketException catch (e, s) {
      log
        ..d('socket Exception')
        ..d(e, stackTrace: s);
      return ApiResponse(
        isSuccessful: false,
        message: 'Please check your internet connection or try again later',
      );
    } on Exception catch (e, s) {
      log
        ..d('Exception')
        ..d(e, stackTrace: s);
      return ApiResponse(
        isSuccessful: false,
        message: e.toString(),
      );
    }
  }

  Future<ApiResponse> postData(
    String url, {
    bool hasHeader = false,
    dynamic body,
    Map<String, dynamic>? queryParameters,
    bool cancelFormerRequests = false,
    String? contentType,
    Dio? customClient,
    bool isSysToken = false,
    bool hasXAuthToken = false,
  }) async {
    try {
      final headers = hasHeader ? _buildHeaders(isSysToken: isSysToken) : null;
      log.d('header: $headers');
      final request = await (customClient ?? _client).post(
        url,
        data: body,
        onSendProgress: (count, total) {
          double progress = ((count / total) * 100).floor().toDouble();
          ref.read(uploadProgressProvider.notifier).state = progress;
        },
        options: Options(
          method: 'POST',
          headers: headers,
          contentType: contentType ?? 'application/json',
          followRedirects: false,
          validateStatus: (status) => true,
        ),
      );

      return ApiResponse.response(request);
    } on DioException catch (e, s) {
      log
        ..d('Dio Exception')
        ..d(e, stackTrace: s);
      return e.toApiError();
    } on SocketException catch (e, s) {
      log
        ..d('socket Exception')
        ..d(e, stackTrace: s);
      return ApiResponse(
        isSuccessful: false,
        message: 'Please check your internet connection or try again later',
      );
    } on Exception catch (e, s) {
      log
        ..d('Exception')
        ..d(e, stackTrace: s);
      return ApiResponse(
        isSuccessful: false,
        message: e.toString(),
      );
    }
  }

  Future<ApiResponse> deleteData(
    String url, {
    bool hasHeader = false,
    dynamic body,
    bool cancelFormerRequests = false,
    Map<String, dynamic>? queryParameters,
    Dio? customClient,
    bool isSisToken = false,
  }) async {
    final headers = hasHeader ? _buildHeaders(isSysToken: isSisToken) : null;
    log.d('header: $headers');
    try {
      final request = await (customClient ?? _client).delete(
        url,
        data: body,
        queryParameters: queryParameters,
        options: Options(
          method: 'DELETE',
          headers: headers,
          contentType: 'application/json',
        ),
      );
      return ApiResponse.response(request);
    } on DioException catch (e, s) {
      log.d(e, stackTrace: s);
      return e.toApiError();
    } on SocketException {
      return ApiResponse(
        isSuccessful: false,
        message: 'Please check your internet connection or try again later',
      );
    } on Exception catch (e) {
      return ApiResponse(
        isSuccessful: false,
        message: e.toString(),
      );
    }
  }

  Future<ApiResponse> putData(
    String url, {
    bool hasHeader = false,
    dynamic body,
    bool isSisToken = false,
    bool cancelFormerRequests = false,
    Dio? customClient,
    Map<String, dynamic>? queryParameters,
  }) async {
    final headers = hasHeader ? _buildHeaders(isSysToken: isSisToken) : null;
    log.d('header: $headers');
    try {
      final request = await (customClient ?? _client).put(
        url,
        data: body,
        queryParameters: queryParameters,
        options: Options(
          method: 'PUT',
          headers: headers,
          contentType: 'application/json',
        ),
      );
      return ApiResponse.response(request);
    } on DioException catch (e, s) {
      log.d(e, stackTrace: s);
      return e.toApiError();
    } on SocketException {
      return ApiResponse(
        isSuccessful: false,
        message: 'Please check your internet connection or try again later',
      );
    } on Exception catch (e) {
      return ApiResponse(
        isSuccessful: false,
        message: e.toString(),
      );
    }
  }

  Future<ApiResponse> patchData(
    String url, {
    bool hasHeader = false,
    dynamic body,
    bool isSisToken = false,
    bool cancelFormerRequests = false,
    Dio? customClient,
    Map<String, dynamic>? queryParameters,
  }) async {
    final headers = hasHeader ? _buildHeaders(isSysToken: isSisToken) : null;
    log.d('header: $headers');
    try {
      final request = await (customClient ?? _client).patch(
        url,
        data: body,
        queryParameters: queryParameters,
        options: Options(
          method: 'PATCH',
          headers: headers,
          contentType: 'application/json',
        ),
      );
      return ApiResponse.response(request);
    } on DioException catch (e, s) {
      log.d(e, stackTrace: s);
      return e.toApiError();
    } on SocketException {
      return ApiResponse(
        isSuccessful: false,
        message: 'Please check your internet connection or try again later',
      );
    } catch (e) {
      return ApiResponse(
        isSuccessful: false,
        message: e.toString(),
      );
    }
  }

  Future<ApiResponse> getData(
    String url, {
    bool hasHeader = false,
    bool cancelFormerRequests = false,
    Dio? customClient,
    Map<String, dynamic>? queryParameters,
    bool isRefreshing = false,
    bool isSysToken = false,
    String? contentType,
  }) async {
    try {
      final headers = hasHeader ? _buildHeaders(isSysToken: isSysToken) : null;
      log.d('header: $headers');

      final request = await (customClient ?? _client).get(
        url,
        // cancelToken: token,
        queryParameters: queryParameters,
        options: Options(
          method: 'GET',
          headers: headers,
          contentType: contentType ?? 'application/json',
          followRedirects: false,
          validateStatus: (status) => true,
        ),
      );
      return ApiResponse.response(request);
    } on DioException catch (e, s) {
      log.d(e, stackTrace: s);
      return e.toApiError();
    } on SocketException {
      return ApiResponse(
        isSuccessful: false,
        message: 'Please check your internet connection or try again later',
      );
    } catch (e) {
      return ApiResponse(
        isSuccessful: false,
        message: e.toString(),
      );
    }
  }

  Map<String, dynamic> _buildHeaders({required bool isSysToken}) {
    return isSysToken
        ? {'Sys': 'Bearer ${HiveStorage.sysAuthToken}'}
        : {'Authorization': 'Bearer ${HiveStorage.accessToken}'};
  }

  void cancelAllRequest({bool clearCachedData = false}) {
    // token.cancel();
    if (clearCachedData) {
      HiveStorage.clearAllData();
    }
  }

  /// refresh token
  Future<bool> refreshToken() async {
    log.d('....Refreshing TOKEN');
    try {
      const url = Endpoints.sysAuth;
      final response = await getData(
        url,
        hasHeader: true,
        isRefreshing: true,
      );
      if (response.isSuccessful) {
        final data = response.data;
        HiveStorage.accessToken = data['accessToken'];
        HiveStorage.refreshToken = data['refreshToken'];
        return response.isSuccessful;
      } else {
        return response.isSuccessful;
      }
    } catch (e) {
      return false;
    }
  }

  /// retry
  Future<Response<dynamic>> retry(RequestOptions requestOption) {
    final option = Options(
      method: requestOption.method,
      headers: requestOption.headers,
      sendTimeout: requestOption.sendTimeout,
    );
    return _client.request(
      requestOption.path,
      data: requestOption.data,
      queryParameters: requestOption.queryParameters,
      options: option,
    );
  }

  /// retry
  Future<Response<dynamic>> retryOnResponse({
    required String method,
    required Map<String, dynamic> headers,
    required int? sendoutTime,
    required Object? data,
    required Map<String, dynamic>? queryParameters,
  }) {
    final option = Options(
      method: method,
      headers: headers,
      sendTimeout: Duration(seconds: sendoutTime ?? 30),
    );
    return _client.request(
      Endpoints.baseUrl,
      data: data,
      queryParameters: queryParameters,
      options: option,
    );
  }
}
