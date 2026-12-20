import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:swipe/core/location/models/location_model_exporter.dart';

abstract class UIHandler {
  void showLoader(
    String title,
    String message,
  );
  void goBack();

  Future<void> requestLocationPermission();

  void showVerificationSuccess(
    String title,
    String message, {
    String? buttonText,
    VoidCallback? onTapped,
  });

  String validatePassword(String value);
  String validateEmail(String emailValue);

  Future<Position?> getUserPosition();
  Future<XFile?> pickImage();
  Future<XFile?> compressImage(XFile image);
  Future<List<File>?> pickImages();

  /// 🔹 New: resolve geocoding results
  Future<List<GeoLocationModel>?> getAddresses({
    required double lat,
    required double lng,
  });

  /// 🔹 New: show sheet with resolved address
  void showAddressSetterSheet([GeoLocationModel? initialAddress]);

  void getNotificationPermissions();
  void hideKeyboard();
  void showContactUsBottomSheet();
  void openSwipeTermsOfService(Widget? attachment);
  Future<bool> isNotificationPermissionGranted();
  Future<bool> isLocationPermissionGranted();
  void openBioInputBottomSheet(Function(String) onSaved);

  void openThemeBottomSheet();

  void openPreferenceSheet(
    String label,
    bool isProfile,
    Function(String savedValue) onChange,
  );

  void openDeleteAccountConfirmationSheet();
  void openAccountDeletionEmailField();
  void openLogoutDialog();

  void openPremiumPaymentTypeSelectionSheet(
    Widget paymentInfo,
    double price,
    String currency,
    Function onPayment,
  );

  void eventPassPayment(
    Widget paymentInfo,
    double price,
    String currency,
    String productId,
    String receiverId,
    Function onPayment,
  );

  void therapyBooking(
    Widget paymentInfo,
    double price,
    String currency,
    String productId,
    String receiverId,
    Function onPayment,
  );

  dynamic pickCustomFile({
    List<String>? extensions,
    FileType? fileType,
    bool isSingle = true,
  });

  Future<String?> compressImageInIsolate(String path);

  void showSuccessSubscriptionBox();
  void showSuccessProfileBoostingBox();
  void showCancelSubscriptionSheet();
  void openAudioCentricBottomSheet();
}
