import 'dart:async';

import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/location/models/geo_location_model.dart';
import 'package:swipe/core/location/models/suggested_location_model.dart';
import 'package:swipe/core/location/provider/location_provider.dart';
import 'package:swipe/core/location/services/location_service.dart';
import 'package:swipe/core/location/services/location_service_impl.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler_impl.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/authentication/views/widgets/editable_full_address_sheet.dart';

final locationProvider = StateNotifierProvider<LocationNotifier, LocationModel>(
  (ref) {
    final uiHandler = ref.read(authenticationUIHandlerProvider);
    final locationService = ref.read(locationServiceProvider);
    return LocationNotifier(ref, uiHandler, locationService);
  },
);

class LocationModel {
  final bool isLoading;
  final Map<String, dynamic>? locationData;
  final GeoLocationModel? selectedLocation;
  final PredictionInfo? selectedPrediction;

  LocationModel({
    this.isLoading = false,
    this.locationData,
    this.selectedLocation,
    this.selectedPrediction,
  });

  LocationModel copyWith({
    bool? isLoading,
    Map<String, dynamic>? locationData,
    GeoLocationModel? selectedLocation,
    PredictionInfo? selectedPrediction,
  }) {
    return LocationModel(
      isLoading: isLoading ?? this.isLoading,
      locationData: locationData ?? this.locationData,
      selectedLocation: selectedLocation ?? this.selectedLocation,
      selectedPrediction: selectedPrediction ?? this.selectedPrediction,
    );
  }
}

class LocationNotifier extends StateNotifier<LocationModel> {
  final Ref ref;
  final AuthenticationUIHandler uiHandler;
  final ILocationService locationHandler;

  LocationNotifier(this.ref, this.uiHandler, this.locationHandler)
      : super(LocationModel());

  void updateSelection({
    bool isPrediction = false,
    GeoLocationModel? location,
    PredictionInfo? predictionInfo,
  }) {
    if (isPrediction && predictionInfo != null) {
      state = state.copyWith(
          selectedPrediction: predictionInfo, selectedLocation: null);
    } else if (location != null) {
      state =
          state.copyWith(selectedLocation: location, selectedPrediction: null);
    }
  }

  Future<void> createLocation() async {
    try {
      final locationState = ref.read(locationViewModelProvider);

      state = state.copyWith(
        selectedLocation: locationState.selectedLocation,
        selectedPrediction: locationState.selectedPrediction,
      );

      final isPrediction = state.selectedPrediction != null;
      GeoLocationModel? response;

      final address = isPrediction
          ? state.selectedPrediction?.description?.trim()
          : state.selectedLocation?.formattedAddress;

      if (isPrediction) {
        response = await locationHandler.getGeocodingFromPlaceId(
          placeId: state.selectedPrediction!.placeId!,
        );
      } else {
        response = state.selectedLocation;
      }

      final coord = response?.geometry?.location;
      final city =
          _getAddressComponent(response, "administrative_area_level_1");
      final postalCode = _getAddressComponent(response, "postal_code");
      final country = _getAddressComponent(response, "country");

      final addressInfo = {
        "address": address ?? "",
        "geo_location": [coord?.lat, coord?.lng],
        "city": city,
        "postal_code": postalCode,
        "country": country,
      };

      await _initiateConfirmControllers(addressInfo);

      Get.close(1);
      showSwipeBottomSheet(
        Get.context!,
        canDismiss: true,
        child: EditableFullAddressSheet(addressInfo: addressInfo),
      );

      state = state.copyWith(isLoading: false, locationData: addressInfo);
    } catch (e) {
      log.d("Error in createLocation: $e");
      ToastNotification.showSimpleNotification(title: "An error occurred.");
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> updateLocation() async {
    try {
      final locationState = ref.read(locationViewModelProvider);
      final notifier = ref.read(authViewModelProvider.notifier);

      state = state.copyWith(
        selectedLocation: locationState.selectedLocation,
        selectedPrediction: locationState.selectedPrediction,
        isLoading: true,
      );

      final isPrediction = state.selectedPrediction != null;
      GeoLocationModel? response;

      final address = isPrediction
          ? state.selectedPrediction?.description?.trim()
          : state.selectedLocation?.formattedAddress;

      if (isPrediction) {
        response = await locationHandler.getGeocodingFromPlaceId(
          placeId: state.selectedPrediction!.placeId!,
        );
      } else {
        response = state.selectedLocation;
      }

      final coord = response?.geometry?.location;
      final city =
          _getAddressComponent(response, "administrative_area_level_1");
      final postalCode = _getAddressComponent(response, "postal_code");
      final country = _getAddressComponent(response, "country");

      await notifier.updateLocation(
        lat: coord?.lat ?? 0.0,
        long: coord?.lng ?? 0.0,
        address: address ?? "",
        postalCode: postalCode ?? "",
        city: city ?? "",
        country: country ?? "",
      );
    } catch (e) {
      log.d("Error in updateLocation: $e");
      ToastNotification.showSimpleNotification(title: "An error occurred.");
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> completeLocation() async {
    try {
      final notifier = ref.read(authViewModelProvider.notifier);
      final controller = ref.read(textControllersProvider.notifier);

      final address = controller
          .getTextController(TextControllerStrings.confirmAddress)
          .text;
      final city =
          controller.getTextController(TextControllerStrings.confirmCity).text;
      final country = controller
          .getTextController(TextControllerStrings.confirmCountry)
          .text;
      final postalCode = controller
          .getTextController(TextControllerStrings.confirmPostalCode)
          .text;

      const mockLat = 0.0;
      const mockLng = 0.0;

      await notifier.updateLocation(
        lat: mockLat,
        long: mockLng,
        address: address,
        postalCode: postalCode,
        city: city,
        country: country,
      );
    } catch (e) {
      log.d("Error during completeLocation: $e");
      ToastNotification.showSimpleNotification(title: "An error occurred.");
    }
  }

  Future<void> _initiateConfirmControllers(Map<String, dynamic> info) async {
    final control = ref.read(textControllersProvider.notifier);
    control.initializeTextController([
      TextControllerStrings.confirmCity,
      TextControllerStrings.confirmAddress,
      TextControllerStrings.confirmCountry,
      TextControllerStrings.confirmPostalCode,
    ]);

    control.getTextController(TextControllerStrings.confirmCity).text =
        info["city"] ?? "";
    control.getTextController(TextControllerStrings.confirmCountry).text =
        info["country"] ?? "";
    control.getTextController(TextControllerStrings.confirmAddress).text =
        info["address"] ?? "";
    control.getTextController(TextControllerStrings.confirmPostalCode).text =
        info["postal_code"] ?? "";
  }

  String? _getAddressComponent(GeoLocationModel? response, String type) {
    return response?.addressComponents
        ?.firstWhereOrNull((term) => term.types?.contains(type) ?? false)
        ?.longName;
  }

  Future<void> refreshLocation() async {
    if (state.locationData != null) {
      await updateLocation();
    }
  }
}
