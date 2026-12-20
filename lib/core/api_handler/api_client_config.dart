import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http_parser/http_parser.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';

import 'constants.dart';

class BackendService {
  final Dio _dio;
  final bool includeToken;
  final String baseUrl;
  final bool jsonEncodeAllData;
  final bool shouldLog;
  final bool isMultipart;
  final bool isUserToken;
  final bool _isProcessing = false;
  final Queue<Future<Response>> _requestQueue = Queue();

  BackendService(
    this._dio, {
    required this.baseUrl,
    this.shouldLog = false,
    this.includeToken = true,
    this.jsonEncodeAllData = true,
    this.isMultipart = false,
    this.isUserToken = true,
  }) {
    initializeDio();
  }

  /// This allows you set [header] options outside the backend service class
  void setExtraHeaders(Map<String, dynamic> newHeaders) {
    Map<String, dynamic> existingHeaders = _dio.options.headers;
    newHeaders.forEach((key, value) =>
        existingHeaders.update(key, (_) => value, ifAbsent: () => value));
    _dio.options.headers = existingHeaders;
  }

  void initializeDio() {
    //
    _dio.options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(milliseconds: ApiConstants.timeout),
      receiveTimeout: const Duration(milliseconds: ApiConstants.timeout),
      // set request headers
      headers: !isMultipart
          ? {
              'content-Type': 'application/json',
            }
          : {
              'Content-Type': 'multipart/form-data',
            },
      validateStatus: (status) {
        return status! < 600; // Accepts all responses except 500+ errors
      },
    );

    //
    if (!kIsWeb) {
      (_dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
        final HttpClient client = HttpClient();

        client.badCertificateCallback =
            (X509Certificate cert, String host, int port) => true;

        return client;
      };
    }

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: onRequestInterceptors,
      onResponse: onResponseInterceptors,
      onError: onErrorInterceptorHandler,
    ));
  }

  void enqueueRequest(Future<Response<dynamic>> request) {
    _requestQueue.add(request); // Add request to the queue
    if (!_isProcessing) {
      RequestProcessor(
        shouldLog: shouldLog,
      )._processQueue(); // If queue is not being processed, start processing
    }
    if (kDebugMode) log.w('Enqueued request: ${_requestQueue.length}');
  }

  Future<void> setToken(RequestOptions option) async {
    if (!includeToken) return;
    if (isUserToken) {
      String? token = HiveStorage.accessToken;
      log.d("::::The userToken is :::$token");
      option.headers['user-token'] = token;
    } else {
      String? token = HiveStorage.sysAuthToken;
      log.d("::::The xToken is :::$token");
      option.headers['x-token'] = token;
    }
  }

  void onRequestInterceptors(RequestOptions options,
      RequestInterceptorHandler requestInterceptorHandler) async {
    await setToken(options);

    if (shouldLog) {
      '======================================================================>';
      log.d('REQUEST URI ==============[🚀🚀🚀🚀]  ${options.uri}');
      log.d('REQUEST METHOD ==============[🚀🚀🚀🚀]  ${options.method}');
      log.d('REQUEST HEADERS ==============[🚀🚀🚀🚀] ${options.headers}');
      log.d('REQUEST DATA ==============[🚀🚀🚀🚀] ${options.data}');
      if (options.data != null) {
        if (kDebugMode) log.w('${options.data}');
      }
      '======================================================================>';
    }

    if (jsonEncodeAllData && options.data is Map<String, dynamic>) {
      options.data = jsonEncode(options.data, toEncodable: (value) {
        if (value is int || value is double) {
          return value; // Keep numbers as numbers
        }
        return value.toString(); // Convert other types to String
      });
    }

    return requestInterceptorHandler.next(options); //continue
  }

  void onResponseInterceptors(
      Response<dynamic> response, ResponseInterceptorHandler handler) {
    return handler.next(response); // continue
  }

  dynamic onErrorInterceptorHandler(DioException e, handler) {
    return handler.next(e); //continue
  }

  /// This allows you change [baseurl] options outside the backend service class
  void changeBaseUrl(String newBaseUrl) => _dio.options.baseUrl = newBaseUrl;

  dynamic apiResponse({
    dynamic message,
    dynamic errorCode,
    dynamic errorfield,
    dynamic data,
  }) {
    return {
      'message': message ?? 'Something went wrong, Please try again later',
      'errorCode': errorCode ?? '000',
      'errorField': errorfield ?? 'null',
      'data': data
    };
  }

  Future<Response?> handleError(DioException? e) async {
    if (e == null) return null;
    log.d('Error Response: ${e.response}');
    final defaultRequestOptions = RequestOptions(path: '');
    if (e.response?.data["error"]
        .contains("Your token does not have the required scope")) {
      return _buildErrorResponse('Session Expired', defaultRequestOptions);
    }

    final String defaultMessage = 'An error occurred, please try again';

    switch (e.type) {
      case DioExceptionType.cancel:
        return _buildErrorResponse('Request cancelled!', defaultRequestOptions);
      case DioExceptionType.connectionError:
        return _buildErrorResponse(
            'Please check your network connection!', defaultRequestOptions);
      case DioExceptionType.connectionTimeout:
        return _buildErrorResponse(
            'Network connection timed out!', defaultRequestOptions);
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return _buildErrorResponse(
            'Something went wrong. Please try again later!',
            defaultRequestOptions);
      case DioExceptionType.unknown:
        if (e.error is SocketException) {
          return _buildErrorResponse(
              'Please check your network connection!', defaultRequestOptions);
        } else if (e.error is HttpException) {
          return _buildErrorResponse(
              'Network connection issue', defaultRequestOptions);
        }
        break;
      default:
        return _handleHttpError(e, defaultMessage, defaultRequestOptions);
    }
    return null;
  }

  Response _handleHttpError(
    DioException e,
    String defaultMessage,
    RequestOptions requestOptions,
  ) {
    final responseData = e.response?.data;
    final errorCode = e.response?.statusCode?.toString() ?? 'null';
    log.d('${e.response}=================::====>>>>>>>>>>>>>>');
    log.d('RESPONSE HEADERS ==============>  ${e.response?.headers}');
    log.d('RESPONSE STATUSCODE ==============>  ${e.response?.statusCode}');

    return Response(
      data: apiResponse(
        message: responseData?['error'] ?? defaultMessage,
        errorfield: responseData?['errorField'],
        errorCode: responseData != null ? responseData['errorCode'] : errorCode,
        data: responseData,
      ),
      statusCode: e.response?.statusCode ?? 000,
      requestOptions: requestOptions,
    );
  }

  Response _buildErrorResponse(
    String message,
    RequestOptions requestOptions, {
    String? errorCode,
    String? errorField,
    dynamic data,
  }) {
    return Response(
      data: apiResponse(
        message: message,
        errorCode: errorCode,
        errorfield: errorField,
        data: data,
      ),
      requestOptions: requestOptions,
    );
  }

  Dio get dio => _dio;

  // Returns the same instance of dio throughout the application
  BackendService clone() => BackendService(_dio, baseUrl: baseUrl);

  dynamic runCall(Future<Response> data) async {
    try {
      log.d('Something happened1 00');
      return await data;
    } on DioException catch (e) {
      log.d('Something happened1 $e');
      return handleError(e);
    } catch (e) {
      if (kDebugMode) log.e('Something happened $e');
      rethrow;
    }
  }

  Future<Response?> uploadData({
    required List<XFile> files,
    required String bucketType,
    int? timeout,
    Function(int received, int total)? onSendingProgress,
  }) async {
    try {
      log.d("🚀 Upload Started");

      // Set Authorization Token if available
      String? token = HiveStorage.accessToken;
      _dio.options.headers['x-token'] = token;

      // Set timeout if provided
      if (timeout != null) {
        _dio.options.connectTimeout = Duration(milliseconds: timeout);
      }

      // Prepare FormData
      FormData formData = FormData();

      for (var file in files) {
        File fileInfo = File(file.path);
        if (!await fileInfo.exists()) {
          throw Exception("❌ File not found: ${file.path}");
        }

        formData.files.add(
          MapEntry(
            "file",
            await MultipartFile.fromFile(
              file.path,
              contentType: getMimeType(fileInfo),
            ),
          ),
        );
      }

      // Add bucket type field
      formData.fields.add(
        MapEntry(
          "bucket_type",
          bucketType,
        ),
      );

      // Send POST request
      Response response = await _dio.post(
        baseUrl,
        data: formData,
        options: Options(headers: {'content-Type': 'multipart/form-data'}),
        onSendProgress: onSendingProgress,
      );

      log.w(
          "✅ Upload Successful | Status: ${response.statusCode}, Message: ${response.statusMessage}");
      return response;
    } on DioException catch (e) {
      return handleError(e);
    } catch (e) {
      log.d('❌ Unexpected Error: $e');
      rethrow;
    }
  }

  MediaType getMimeType(File file) {
    String fileExtension = file.path.split('.').last.toLowerCase();
    MediaType mimeType;

    // Define MIME types dynamically
    switch (fileExtension) {
      case 'jpg':
        mimeType = MediaType("image", "jpg");
        break;
      case 'jpeg':
        mimeType = MediaType("image", "jpeg");
        break;
      case 'png':
        mimeType = MediaType("image", "png");
        break;
      case 'gif':
        mimeType = MediaType("image", "gif");
        break;
      case 'webp':
        mimeType = MediaType("image", "webp");
        break;
      case 'mp4':
        mimeType = MediaType("video", "mp4");
        break;
      case 'pdf':
        mimeType = MediaType("application", "pdf");
        break;
      default:
        mimeType = MediaType("application", "octet-stream");
    }
    return mimeType;
  }
}

class RequestProcessor {
  final Queue<Response> _requestQueue = Queue<Response>();
  bool _isProcessing = false;
  final bool shouldLog;

  RequestProcessor({required this.shouldLog});

  Future<void> _processQueue() async {
    if (_isProcessing) return;
    _isProcessing = true;

    while (_requestQueue.isNotEmpty) {
      final endpoint = _requestQueue.first;
      log.d('Processing endpoint: $endpoint');

      try {
        final response = _requestQueue.removeFirst();
        log.d('Processed endpoint: ${response.requestOptions.path}');

        if (shouldLog) {
          log.d('Response: ${response.statusCode}');
        }
      } catch (e) {
        log.e('Error processing request: $e');
      }
    }
    _isProcessing = false;
    log.d('Queue processing complete');
  }
}
