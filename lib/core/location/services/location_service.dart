import 'package:geolocator/geolocator.dart';
import 'package:swipe/core/location/models/geo_location_model.dart';

/// Abstraction for Location Service
abstract class ILocationService {
  Future<Position?> getCurrentLocation();

  Future<void> requestPermission();

  Future<List<GeoLocationModel>?> getUserAddresses({
    required double lat,
    required double lng,
  });

  Future<GeoLocationModel?> getGeocodingFromPlaceId({
    required String placeId,
  });

  Future<void> searchLocationByQuery({
    required String query,
    required Function(bool isPortalSearch, dynamic response) onSearch,
  });
}
