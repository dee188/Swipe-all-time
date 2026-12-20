import 'package:geolocator/geolocator.dart';
import 'location_model_exporter.dart';

class LocationServiceState {
  final bool isLoading;
  final bool isSearching;
  final Position? position;
  final String? address;
  final List<GeoLocationModel>? locations;
  final List<GeoLocationModel>? searchLocations;
  final GeoLocationModel? selectedLocation;
  final List<PredictionInfo>? predictions;
  final PredictionInfo? selectedPrediction;

  LocationServiceState({
    this.position,
    this.address,
    this.isLoading = false,
    this.isSearching = false,
    this.locations,
    this.searchLocations,
    this.predictions,
    this.selectedLocation,
    this.selectedPrediction,
  });

  LocationServiceState copyWith({
    Position? position,
    String? address,
    List<GeoLocationModel>? locations,
    List<GeoLocationModel>? searchLocations,
    bool? isLoading,
    bool? isSearching,
    List<PredictionInfo>? predictions,
    GeoLocationModel? selectedLocation,
    PredictionInfo? selectedPrediction,
  }) {
    return LocationServiceState(
      position: position ?? this.position,
      address: address ?? this.address,
      locations: locations != null ? List.from(locations) : this.locations,
      searchLocations:
          searchLocations != null ? List.from(searchLocations) : null,
      isLoading: isLoading ?? this.isLoading,
      isSearching: isSearching ?? this.isSearching,
      predictions: predictions != null ? List.from(predictions) : null,
      selectedLocation: selectedLocation ?? this.selectedLocation,
      selectedPrediction: selectedPrediction ?? this.selectedPrediction,
    );
  }

  // LocationServiceState copyWith({
  //   Position? position,
  //   String? address,
  //   List<GeoLocationModel>? locations,
  //   List<GeoLocationModel>? searchLocations,
  //   bool? isLoading,
  //   bool? isSearching,
  //   List<PredictionInfo>? predictions,
  //   GeoLocationModel? selectedLocation,
  //   PredictionInfo? selectedPrediction,
  // }) {
  //   return LocationServiceState(
  //     position: position ?? this.position,
  //     address: address ?? this.address,
  //     locations: locations ?? this.locations,
  //     searchLocations: searchLocations ?? this.searchLocations,
  //     isLoading: isLoading ?? this.isLoading,
  //     isSearching: isSearching ?? this.isSearching,
  //     predictions: predictions ?? this.predictions,
  //     selectedLocation: selectedLocation ?? this.selectedLocation,
  //     selectedPrediction: selectedPrediction ?? this.selectedPrediction,
  //   );
  // }
}
