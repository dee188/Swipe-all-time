// import 'dart:convert';

// import 'package:dio/dio.dart';
// import 'package:flutter/foundation.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/core/api_handler/api_client_config.dart';
// import 'package:swipe/core/api_handler/api_handler_models.dart';
// import 'package:swipe/core/api_handler/endpoints.dart';
// import 'package:swipe/cores/others/logger_service.dart';
// import 'package:swipe/modules/events/presentation/shared/data/models/country.dart';

// Provider<CountryService> countryServiceProvider = Provider(
//   (ref) => CountryService(
//     ref.read(backendServiceProvider),
//   ),
// );

// final Provider<BackendService> backendServiceProvider = Provider(
//   (ref) => BackendService(
//     Dio(),
//     baseUrl: Endpoints.countryUrl,
//     shouldLog: true,
//     includeToken: true,
//   ),
// );

// class CountryService {
//   final BackendService apiServices;

//   CountryService(this.apiServices);

//   Future<ResponseModel<T>> executeRequest<T>(
//     Future<Response> Function() request, {
//     T Function(dynamic)? dataParser,
//   }) async {
//     try {
//       DateTime startTime = DateTime.now();
//       Response response = await request();
//       Duration duration = DateTime.now().difference(startTime);

//       if (kDebugMode) {
//         log.w('Request Time: ${duration.inMilliseconds} ms');
//       }

//       final int statusCode = response.statusCode ?? 0;
//       log.d(jsonEncode(response.data));

//       if (statusCode == 200 || statusCode == 201) {
//         return ResponseModel<T>(
//           valid: true,
//           statusCode: statusCode,
//           message: response.statusMessage,
//           data: dataParser != null ? dataParser(response.data) : null,
//         );
//       }

//       return ResponseModel<T>(
//         error: ErrorModel.fromJson(response.data),
//         statusCode: statusCode,
//         message: response.data['message'] ?? 'Unknown error',
//       );
//     } catch (e, stackTrace) {
//       log.e('Request Error: $e', error: e, stackTrace: stackTrace);
//       return ResponseModel<T>(
//         error: ErrorModel(),
//         statusCode: 0,
//         message: 'An error occurred.',
//       );
//     }
//   }

//   Future<ResponseModel<List<CityItem>?>> getAllCities(String country) {
//     return executeRequest(
//       () => apiServices.dio.get(
//         "",
//         queryParameters: {"country": country},
//       ),
//       dataParser: (data) => Cities.fromJson(data).data,
//     );
//   }
// }
