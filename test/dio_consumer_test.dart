// import 'package:dio/dio.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:mockito/mockito.dart';
// import 'package:swipe/core/api/dio_consumer.dart';

// import 'location_service_test.mocks.dart'; // Update with your actual import

// void main() {
//   late MockDio mockDio;
//   late DioConsumer dioConsumer;

//   setUp(() {
//     mockDio = MockDio();

//     // Stub the interceptors getter
//     when(mockDio.interceptors).thenReturn(Interceptors());

//     dioConsumer = DioConsumer(client: mockDio);
//   });

//   group('DioConsumer', () {
//     test('should return JSON response for GET request', () async {
//       // Arrange
//       const path = '/test-endpoint';
//       final jsonResponse = {'key': 'value'};
//       when(mockDio.get(
//         path,
//         queryParameters: anyNamed('queryParameters'),
//         options: anyNamed('options'),
//       )).thenAnswer((_) async => Response(
//             data: jsonResponse,
//             statusCode: 200,
//             requestOptions: RequestOptions(path: path),
//           ));

//       // Act
//       final result = await dioConsumer.get(path);

//       // Assert
//       expect(result, jsonResponse);
//       verify(mockDio.get(path,
//               queryParameters: null, options: anyNamed('options')))
//           .called(1);
//     });

//     test('should handle DioException correctly', () async {
//       // Arrange
//       const path = '/error-endpoint';
//       when(mockDio.get(
//         path,
//         queryParameters: anyNamed('queryParameters'),
//         options: anyNamed('options'),
//       )).thenThrow(DioException(
//         requestOptions: RequestOptions(path: path),
//         type: DioExceptionType.connectionTimeout,
//         error: 'Connection timeout',
//       ));

//       // Act
//       final result = await dioConsumer.get(path);

//       // Assert
//       expect(result, {'error': 'An error occurred, please try again later.'});
//       verify(mockDio.get(path,
//               queryParameters: null, options: anyNamed('options')))
//           .called(1);
//     });

//     test('should return binary data for GET request with binary response',
//         () async {
//       // Arrange
//       const path = '/binary-endpoint';
//       final binaryData = [0xFF, 0xD8, 0xFF];
//       when(mockDio.get(
//         path,
//         queryParameters: anyNamed('queryParameters'),
//         options: anyNamed('options'),
//       )).thenAnswer((_) async => Response(
//             data: binaryData,
//             statusCode: 200,
//             headers: Headers.fromMap({
//               'content-type': ['application/octet-stream']
//             }),
//             requestOptions: RequestOptions(path: path),
//           ));

//       // Act
//       final result = await dioConsumer.get(path);

//       // Assert
//       expect(result, binaryData);
//       verify(mockDio.get(path,
//               queryParameters: null, options: anyNamed('options')))
//           .called(1);
//     });
//   });
// }
