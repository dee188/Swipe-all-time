// import 'package:dio/dio.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:mockito/annotations.dart';
// import 'package:swipe/core/api/api_consumer.dart';
// import 'package:swipe/modules/authentication/presentation/shared/riverpod/ui_handler_impl.dart';

// @GenerateMocks([GeolocatorPlatform, ApiConsumer, Dio, AuthenticationUIHandler])
// void main() {
// late MockGeolocatorPlatform mockGeolocator;
// late MockDio mockDio;
// late DioConsumer mockApiRunner;
// late LocationServiceImpl locationService;
//
// setUp(() {
//   setupLocator();
//   mockGeolocator = MockGeolocatorPlatform();
//   mockDio = MockDio();
//   when(mockDio.interceptors).thenReturn(Interceptors());
//   mockApiRunner = DioConsumer(client: mockDio);
//   locationService = LocationServiceImpl(googleMapsApiKey: 'test_api_key');
// });
//
// group('getCurrentLocation', () {
//   test('should throw exception when location services are disabled', () async {
//     // Arrange
//     when(mockGeolocator.isLocationServiceEnabled()).thenAnswer((_) async => false);
//
//     // Act & Assert
//     expect(
//       locationService.getCurrentLocation(),
//       throwsA(isA<Exception>().having((e) => e.toString(), 'message', contains('Location services are disabled'))),
//     );
//   });
//
//   test('should throw exception when permissions are denied', () async {
//     // Arrange
//     when(mockGeolocator.isLocationServiceEnabled()).thenAnswer((_) async => true);
//     when(mockGeolocator.checkPermission()).thenAnswer((_) async => LocationPermission.denied);
//     when(mockGeolocator.requestPermission()).thenAnswer((_) async => LocationPermission.denied);
//
//     // Act & Assert
//     expect(
//       locationService.getCurrentLocation(),
//       throwsA(isA<Exception>().having((e) => e.toString(), 'message', contains('Location permissions are denied'))),
//     );
//   });
//
//   test('should throw exception when permissions are denied forever', () async {
//     // Arrange
//     when(mockGeolocator.isLocationServiceEnabled()).thenAnswer((_) async => true);
//     when(mockGeolocator.checkPermission()).thenAnswer((_) async => LocationPermission.deniedForever);
//
//     // Act & Assert
//     expect(
//       locationService.getCurrentLocation(),
//       throwsA(isA<Exception>().having((e) => e.toString(), 'message', contains('Location permissions are permanently denied'))),
//     );
//   });
//
//   test('should return position when location services and permissions are granted', () async {
//     // Arrange
//     final position = Position(
//       latitude: 12.34,
//       longitude: 56.78,
//       timestamp: DateTime.now(),
//       accuracy: 0.0,
//       altitude: 0.0,
//       heading: 0.0,
//       speed: 0.0,
//       speedAccuracy: 0.0,
//       altitudeAccuracy: 0,
//       headingAccuracy: 0,
//     );
//
//     when(mockGeolocator.isLocationServiceEnabled()).thenAnswer((_) async => true);
//     when(mockGeolocator.checkPermission()).thenAnswer((_) async => LocationPermission.whileInUse);
//     when(mockGeolocator.getCurrentPosition(locationSettings: anyNamed('locationSettings'))).thenAnswer((_) async => position);
//
//     // Act
//     final result = await locationService.getCurrentLocation();
//
//     // Assert
//     expect(result, position);
//   });
// });
//
// group('getUserAddress', () {
//   test('should return address when API returns a valid response', () async {
//     // Arrange
//     const lat = 12.34;
//     const lng = 56.78;
//     const url = "https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=test_api_key";
//
//     final apiResponse = {
//       'status_and_likes': 'OK',
//       'results': [
//         {'formatted_address': '123 Main St, City, Country'}
//       ],
//     };
//
//     when(mockApiRunner.get(url)).thenAnswer((_) async => Response(
//           data: jsonEncode(apiResponse),
//           statusCode: 200,
//           requestOptions: RequestOptions(path: url),
//         ));
//
//     // Act
//     final result = await locationService.getUserAddress(lat: lat, lng: lng);
//
//     // Assert
//     expect(result, '123 Main St, City, Country');
//   });
//
//   test('should return null when API returns an error', () async {
//     // Arrange
//     const lat = 12.34;
//     const lng = 56.78;
//     const url = "https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=test_api_key";
//
//     final apiResponse = {'status_and_likes': 'ERROR'};
//
//     when(mockApiRunner.get(url)).thenAnswer((_) async => Response(
//           data: jsonEncode(apiResponse),
//           statusCode: 200,
//           requestOptions: RequestOptions(path: url),
//         ));
//
//     // Act
//     final result = await locationService.getUserAddress(lat: lat, lng: lng);
//
//     // Assert
//     expect(result, null);
//   });
//
//   test('should return null when no addresses are found', () async {
//     // Arrange
//     const lat = 12.34;
//     const lng = 56.78;
//     const url = "https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=test_api_key";
//
//     final apiResponse = {'status_and_likes': 'OK', 'results': []};
//
//     when(mockApiRunner.get(url)).thenAnswer((_) async => Response(
//           data: jsonEncode(apiResponse),
//           statusCode: 200,
//           requestOptions: RequestOptions(path: url),
//         ));
//
//     // Act
//     final result = await locationService.getUserAddress(lat: lat, lng: lng);
//
//     // Assert
//     expect(result, null);
//   });
// });
// }
