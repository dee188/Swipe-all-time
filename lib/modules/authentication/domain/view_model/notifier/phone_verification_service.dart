import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler.dart';

class PhoneVerificationService {
  final UIHandler uiHandler;

  PhoneVerificationService(this.uiHandler);

  String validatePassword(String value) {
    return uiHandler.validatePassword(value);
  }

  String validateEmail(String emailValue) {
    return uiHandler.validateEmail(emailValue);
  }

  Future<void> setUserLocation() async {
    uiHandler.showLoader(
      "Setting Location",
      "Please hold while we set your location",
    );

    final position = await uiHandler.getUserPosition();
    uiHandler.goBack();

    if (position != null) {
      final addresses = await uiHandler.getAddresses(
        lat: position.latitude,
        lng: position.longitude,
      );

      if (addresses != null && addresses.isNotEmpty) {
        uiHandler.showAddressSetterSheet(addresses.first);
      } else {
        ToastNotification.showSimpleNotification(
          title: "Could not resolve address",
        );
      }
    }
  }

  Future<void> requestLocationPermissionOnly() async {
    await uiHandler.requestLocationPermission();
  }

  void setupNotification() {
    uiHandler.getNotificationPermissions();
  }
}
