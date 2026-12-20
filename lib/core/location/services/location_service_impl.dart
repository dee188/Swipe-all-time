import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/location/models/location_model_exporter.dart';
import 'package:swipe/core/utils/config_reader.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/cores/others/logger_service.dart';

import 'location_service.dart';

/// Location Service Provider using Riverpod
final locationServiceProvider = Provider<ILocationService>((ref) {
  String? googleMapsApiKey = ConfigReader.get<String>("google_maps_api_key");
  return LocationServiceImpl(googleMapsApiKey: googleMapsApiKey!);
});

class LocationServiceImpl implements ILocationService {
  final String googleMapsApiKey;
  LocationServiceImpl({required this.googleMapsApiKey});

  @override
  Future<Position?> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ToastNotification.showSimpleNotification(
        title: "Please enable your device location service (GPS).",
      );
      return null;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100,
      ),
    );
  }

  @override
  Future<void> requestPermission() async {
    await Geolocator.requestPermission();
  }

  @override
  Future<List<GeoLocationModel>?> getUserAddresses({
    required double lat,
    required double lng,
  }) async {
    log.d('THIS IS LAT: $lat, LNG: $lng and KEY: $googleMapsApiKey');
    final url =
        "https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$googleMapsApiKey";

    try {
      final res = await Dio().get(url);
      final Map<String, dynamic> jsonResponse = res.data;

      if (jsonResponse["status"] == "OK") {
        final List<dynamic> addresses = jsonResponse['results'];
        return geoLocationModelFromJson(jsonEncode(addresses));
      } else {
        log.e(
            "Geocoding failed: ${jsonResponse["status"]} - ${jsonResponse["error_message"]}");
        return null;
      }
    } catch (e) {
      log.e("Error fetching geocode: $e");
      return null;
    }
  }

  @override
  Future<void> searchLocationByQuery({
    required String query,
    required Function(bool isPostalSearch, dynamic response) onSearch,
  }) async {
    final isPostalCode = HelperFunctions.isPostalCode(query);
    final url = isPostalCode
        ? "https://maps.googleapis.com/maps/api/geocode/json?address=$query&key=$googleMapsApiKey"
        : "https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$query&key=$googleMapsApiKey";

    try {
      final res = await Dio().get(url);
      final Map<String, dynamic> jsonResponse = res.data;

      if (jsonResponse["status"] == "OK") {
        if (isPostalCode) {
          final List<dynamic> addresses = jsonResponse['results'];
          final data = geoLocationModelFromJson(jsonEncode(addresses));
          onSearch(isPostalCode, data);
        } else {
          final List<dynamic> predictions = jsonResponse['predictions'];
          final data =
              predictions.map((p) => PredictionInfo.fromJson(p)).toList();
          onSearch(isPostalCode, data);
        }
      } else {
        log.e(
            "Search failed: ${jsonResponse["status"]} - ${jsonResponse["error_message"]}");
        onSearch(isPostalCode, null);
      }
    } catch (e) {
      log.e("Search error: $e");
      onSearch(isPostalCode, null);
    }
  }

  @override
  Future<GeoLocationModel?> getGeocodingFromPlaceId({
    required String placeId,
  }) async {
    final url =
        "https://maps.googleapis.com/maps/api/geocode/json?place_id=$placeId&key=$googleMapsApiKey";

    try {
      final res = await Dio().get(url);
      final Map<String, dynamic> jsonResponse = res.data;

      if (jsonResponse["status"] == "OK") {
        final results = jsonResponse['results'] as List;
        if (results.isNotEmpty) {
          return GeoLocationModel.fromJson(results.first);
        }
      }
    } catch (e) {
      log.e("Geocoding placeId error: $e");
    }
    return null;
  }
}
