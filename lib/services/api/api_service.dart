// api_service.dart
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/api_client_config.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/services/api/api_response.dart';

final apiServicesProvider = Provider((ref) => ApiServices(ref));
final uploadProgressProvider = StateProvider<double>((ref) => 0);

class ApiServices {
  final Ref ref;
  late final BackendService _backend;

  ApiServices(this.ref) {
    // Use ONE shared Dio across the whole app
    final dio = Dio();
    _backend = BackendService(
      dio,
      baseUrl: Endpoints.baseUrl,
      shouldLog: kDebugMode,
      includeToken: true, // user-token comes from BackendService
      jsonEncodeAllData: true, // safe JSON encoding of Map bodies
      isMultipart: false,
      isUserToken: true,
    );

    // Optional: application-level interceptor (adds nothing if you don't need it)
    _backend.dio.interceptors.add(
      InterceptorsWrapper(
        onResponse: (r, h) {
          if (kDebugMode) {
            log.d(
                '📥 ${r.requestOptions.method} ${r.realUri} → ${r.statusCode}');
          }
          return h.next(r);
        },
        onError: (e, h) {
          if (kDebugMode) {
            log.e('❌ ${e.requestOptions.method} ${e.requestOptions.uri} '
                '→ ${e.response?.statusCode}');
          }
          return h.next(e);
        },
      ),
    );
  }

  /* ————————————————————————  INTERNAL HELPERS  ———————————————————————— */

  Future<String?> _deviceHeader() async {
    final info = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final android = await info.androidInfo;
      return '${android.manufacturer}-${android.model}';
    } else if (Platform.isIOS) {
      final ios = await info.iosInfo;
      return '${ios.name}-${ios.model}';
    }
    return null;
  }

  /// Populates auth / user-agent headers and registers them with BackendService.
  Future<void> _applyStandardHeaders(Map<String, dynamic> hdr) async {
    final device = await _deviceHeader();
    if (device != null) hdr['x-user-agent'] = device;
    _backend.setExtraHeaders(hdr);
  }

  Map<String, dynamic> _authHeaders({
    bool isRegistration = false,
    bool hasXAuthToken = false,
    bool isOtpToken = false,
    bool isRefresh = false,
  }) {
    if (isRegistration) {
      return {
        if (hasXAuthToken) 'x-auth-token': HiveStorage.accessToken,
      };
    }
    if (isRefresh) {
      return {
        'x-refresh-token': HiveStorage.refreshToken,
      };
    }
    final token =
        isOtpToken ? HiveStorage.sysAuthToken : HiveStorage.accessToken;
    return {
      'Authorization': 'Bearer $token',
    };
  }

  Future<ApiResponses> _perform(Future<Response> call) async {
    final Response? raw = await _backend.runCall(call);
    return ApiResponses.response(raw!);
  }

  /* ————————————————————————  PUBLIC API  ———————————————————————— */

  Future<ApiResponses> postData(
    String url, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    bool isRegistration = false,
    bool hasXAuthToken = false,
    bool isOtpToken = false,
    String? contentType,
  }) async {
    await _applyStandardHeaders(
      _authHeaders(
        isRegistration: isRegistration,
        hasXAuthToken: hasXAuthToken,
        isOtpToken: isOtpToken,
      ),
    );

    final call = _backend.dio.post(
      url,
      data: body,
      queryParameters: queryParameters,
      options: Options(
        contentType: contentType ?? 'application/json',
      ),
      onSendProgress: (c, t) {
        ref.read(uploadProgressProvider.notifier).state =
            t == 0 ? 0 : (c / t * 100).floorToDouble();
      },
    );
    return _perform(call);
  }

  Future<ApiResponses> getData(
    String url, {
    Map<String, dynamic>? queryParameters,
    bool isRefresh = false,
    String? contentType,
  }) async {
    await _applyStandardHeaders(_authHeaders(isRefresh: isRefresh));

    final call = _backend.dio.get(
      url,
      queryParameters: queryParameters,
      options: Options(contentType: contentType ?? 'application/json'),
    );
    return _perform(call);
  }

  Future<ApiResponses> deleteData(
    String url, {
    dynamic body,
  }) async {
    await _applyStandardHeaders(_authHeaders());

    final call = _backend.dio.delete(url, data: body);
    return _perform(call);
  }

  Future<ApiResponses> putData(
    String url, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
  }) async {
    await _applyStandardHeaders(_authHeaders());

    final call = _backend.dio.put(
      url,
      data: body,
      queryParameters: queryParameters,
    );
    return _perform(call);
  }

  Future<ApiResponses> patchData(
    String url, {
    dynamic body,
  }) async {
    await _applyStandardHeaders(_authHeaders());

    final call = _backend.dio.patch(url, data: body);
    return _perform(call);
  }

  /* ————————————————————————  FILE UPLOAD  ———————————————————————— */

  /// Sends files to `[Endpoints.baseUrl]` using `BackendService.uploadData`.
  Future<ApiResponses> uploadFiles({
    required List<XFile> files,
    required String bucketType,
    int? timeout,
  }) async {
    final Response? raw = await _backend.uploadData(
      files: files,
      bucketType: bucketType,
      timeout: timeout,
      onSendingProgress: (c, t) {
        ref.read(uploadProgressProvider.notifier).state =
            t == 0 ? 0 : (c / t * 100).floorToDouble();
      },
    );
    return ApiResponses.response(raw!);
  }

  /* ————————————————————————  RETRY HELPERS (if you still need them)  ———————————————————————— */

  Future<Response<dynamic>> retry(RequestOptions opts) {
    final o = Options(
      method: opts.method,
      headers: opts.headers,
      sendTimeout: opts.sendTimeout,
    );
    return _backend.dio.request(
      opts.path,
      data: opts.data,
      queryParameters: opts.queryParameters,
      options: o,
    );
  }
}
