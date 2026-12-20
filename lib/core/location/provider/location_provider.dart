import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/location/models/location_details.dart';
import 'package:swipe/core/location/models/location_model_exporter.dart';
import 'package:swipe/core/location/services/location_service.dart';
import 'package:swipe/core/location/services/location_service_impl.dart';
import 'package:swipe/cores/others/logger_service.dart';

/// Location ViewModel Provider using Riverpod
final locationViewModelProvider =
    StateNotifierProvider<LocationViewNotifier, LocationServiceState>((
  ref,
) {
  final locationService = ref.watch(locationServiceProvider);
  return LocationViewNotifier(locationService);
});

/// ViewModel for Location Retrieval
class LocationViewNotifier extends StateNotifier<LocationServiceState> {
  final ILocationService _locationService;

  LocationViewNotifier(this._locationService) : super(LocationServiceState());

  void updateState(Map<String, dynamic> data) {
    state = state.copyWith(
      isLoading: data['isLoading'] ?? state.isLoading,
      isSearching: data['isSearching'] ?? state.isSearching,
      locations: data["locations"] ?? state.locations,
      searchLocations: data["searchLocations"] ?? state.searchLocations,
      position: data["position"] ?? state.position,
      address: data["address"] ?? state.address,
      predictions: data["predictions"] ?? state.predictions,
      selectedLocation: data["selectedLocation"] ?? state.selectedLocation,
      selectedPrediction:
          data["selectedPrediction"] ?? state.selectedPrediction,
    );
  }

  Future<void> fetchCurrentLocationAndAddress() async {
    try {
      updateState({"isLoading": true});
      final position = await _locationService.getCurrentLocation();
      final List<GeoLocationModel>? locations =
          await _locationService.getUserAddresses(
        lat: position!.latitude,
        lng: position.longitude,
      );

      log.d(":::::::: ${locations!.first.formattedAddress}");

      updateState({
        "locations": locations,
        "position": position,
        "address": locations.first.formattedAddress ?? "",
        "selectedLocation": locations.first,
        "isLoading": false,
      });
    } catch (e, stack) {
      log.e("Error fetching location and address: $e\n$stack");
      updateState({"isLoading": false});
    }
  }

  Future<void> searchLocations(String query) async {
    if (query.isEmpty) {
      updateState({
        "searchLocations": [GeoLocationModel()],
        "predictions": [PredictionInfo()],
      });
      return;
    }
    try {
      updateState({"isSearching": true});
      await _locationService.searchLocationByQuery(
          query: query,
          onSearch: (isPortal, data) {
            if (isPortal) {
              updateState({
                "searchLocations": data,
                "isSearching": false,
                "predictions": [PredictionInfo()],
              });
            } else {
              updateState({
                "searchLocations": [GeoLocationModel()],
                "isSearching": false,
                "predictions": data,
              });
            }
          });
    } catch (e, stack) {
      log.e("Error fetching location and address: $e\n$stack");
      updateState({"isSearching": false});
    }
  }

  String? _getAddressComponent(GeoLocationModel response, String type) {
    return response.addressComponents
        ?.firstWhereOrNull(
          (term) => term.types!.contains(type),
        )
        ?.longName;
  }

  Future<LocationDetails?> getLocationDetails() async {
    Map<String, dynamic> payload = {};
    final isPrediction = state.selectedPrediction != null;
    GeoLocationModel? response;
    if (isPrediction) {
      response = await _locationService.getGeocodingFromPlaceId(
        placeId: state.selectedPrediction!.placeId!,
      );
      payload["address"] = state.selectedPrediction!.description!.trim();
    } else {
      if (state.selectedLocation == null) return null;
      response = state.selectedLocation;
      payload["address"] = response?.formattedAddress;
    }

    if (response != null) {
      final coord = response.geometry?.location;
      payload["geo_location"] = [coord?.lat, coord?.lng];
      payload["city"] =
          _getAddressComponent(response, "administrative_area_level_1");
      payload["postal_code"] = _getAddressComponent(response, "postal_code");
      payload["country"] = _getAddressComponent(response, "country");
    }
    log.d(":::The payload info::: $payload");
    return LocationDetails.fromJson(payload);
  }

  void updateSelection({
    required bool isPrediction,
    PredictionInfo? predictionInfo,
    GeoLocationModel? location,
  }) {
    state = state.copyWith(
      selectedPrediction: isPrediction ? predictionInfo : null,
      selectedLocation: isPrediction ? null : location,
      searchLocations: null,
      predictions: null,
    );
  }
}
