import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:permission_handler/permission_handler.dart';
import 'package:swipe/core/audio_handler/audio_service.dart';
import 'package:swipe/core/file_handler/file_service.dart';
import 'package:swipe/core/image_handler/image_service.dart';
import 'package:swipe/core/location/models/location_model_exporter.dart';
import 'package:swipe/core/location/services/location_service_impl.dart';
import 'package:swipe/firebase_init.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/permission_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/permissions_checker.dart'
    as shared;
import 'package:swipe/modules/authentication/views/widgets/auth_profile_widget_exporter.dart';
import 'package:swipe/modules/authentication/views/widgets/onboarding_widgets_exporter.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/event_pass_payment.dart';
import 'package:swipe/modules/profile/views/components/log_out_confirmation_dialog.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/components/booking_payment_sheet.dart';
import 'package:swipe/modules/profile/views/widgets/account_settings_widget_exporter.dart';
import 'package:swipe/modules/profile/views/widgets/subscription_widget_exporter.dart';

import 'ui_handler.dart';

final authenticationUIHandlerProvider = Provider<AuthenticationUIHandler>(
  (ref) {
    final imageService = ref.read(localImageServiceProvider);
    final audioService = ref.read(audioServiceProvider);
    final fileService = ref.read(fileServiceProvider);
    return AuthenticationUIHandler(
      imageService: imageService,
      ref: ref,
      audioService: audioService,
      fileService: fileService,
    );
  },
);

class AuthenticationUIHandler implements UIHandler {
  final LocalImageService _imageService;
  final FileServiceNotifier fileService;
  final Ref _ref;

  AuthenticationUIHandler({
    required LocalImageService imageService,
    required AudioService audioService,
    required this.fileService,
    required Ref ref,
  })  : _imageService = imageService,
        _ref = ref;

  // ----------------------------------------------------------
  // 🧭 LOADING / FEEDBACK UTILITIES
  // ----------------------------------------------------------

  @override
  void showLoader(String title, String message) {
    HelperFunctions.openBottomSheetLoader(title, message);
  }

  @override
  void goBack() => Get.back();

  @override
  Future<void> requestLocationPermission() async {
    await _ref.read(locationServiceProvider).requestPermission();
  }

  @override
  void showVerificationSuccess(
    String title,
    String message, {
    String? buttonText,
    VoidCallback? onTapped,
  }) {
    HelperFunctions.openBottomSheetHandShake(
      title,
      message,
      buttonText: buttonText,
      onTapped: onTapped,
    );
  }

  // ----------------------------------------------------------
  // 🧩 VALIDATION HELPERS
  // ----------------------------------------------------------

  @override
  String validatePassword(String value) {
    if (value.isEmpty) return 'Password cannot be empty';
    if (value.length < 6) return 'Password must be at least 6 characters long';
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must include at least one uppercase letter';
    }
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Password must include at least one lowercase letter';
    }
    if (!RegExp(r'\d').hasMatch(value)) {
      return 'Password must include at least one number';
    }
    if (!RegExp(r'[@$!%*?&#]').hasMatch(value)) {
      return 'Password must include at least one special character (@\$!%*?&#)';
    }
    return "";
  }

  @override
  String validateEmail(String emailValue) {
    if (emailValue.isEmpty) return 'Email cannot be empty';
    if (!GetUtils.isEmail(emailValue)) return 'Invalid email format';
    return "";
  }

  // ----------------------------------------------------------
  // 📍 LOCATION HANDLING
  // ----------------------------------------------------------

  @override
  Future<Position?> getUserPosition() async {
    return await _ref.read(locationServiceProvider).getCurrentLocation();
  }

  @override
  Future<List<GeoLocationModel>?> getAddresses({
    required double lat,
    required double lng,
  }) async {
    return await _ref
        .read(locationServiceProvider)
        .getUserAddresses(lat: lat, lng: lng);
  }

  @override
  void showAddressSetterSheet([GeoLocationModel? initialAddress]) {
    showSwipeBottomSheet(
      Get.context!,
      showCloseIcon: true,
      child: SetLocationBottomSheetBox(),
    );
  }

  // ----------------------------------------------------------
  // 🔔 NOTIFICATIONS & PERMISSIONS
  // ----------------------------------------------------------

  @override
  Future<void> getNotificationPermissions() async {
    try {
      LoggerService.logInfo("🔔 Initializing notification permission flow...");
      await NotificationsController().initialize();
      NotificationsController().requestPermission();

      // Request via Riverpod permission checker
      await _ref
          .read(shared.permissionCheckerProvider.notifier)
          .checkPermissions([shared.PermissionType.notification]);

      final isGranted = await isNotificationPermissionGranted();
      LoggerService.logInfo(
        "📬 Notification permission status: ${isGranted ? 'GRANTED' : 'DENIED'}",
      );
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'Error requesting notification permissions',
      );
    }
  }

  @override
  Future<bool> isLocationPermissionGranted() async {
    try {
      final granted = await _ref
          .read(permissionServiceProvider)
          .isLocationPermissionGranted();
      LoggerService.logInfo("📍 Location permission: $granted");
      return granted;
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'Failed to check location permission',
      );
      return false;
    }
  }

  @override
  Future<bool> isNotificationPermissionGranted() async {
    try {
      if (await Permission.notification.isGranted) return true;

      final platformImpl = FlutterLocalNotificationsPlugin()
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();

      final result = await platformImpl?.checkPermissions();
      final isEnabled = result?.isEnabled ?? false;

      LoggerService.logInfo("🔔 iOS Notification permission: $isEnabled");
      return isEnabled;
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'Failed to check notification permission',
      );
      return false;
    }
  }

  // ----------------------------------------------------------
  // 🖼 IMAGE / FILE HANDLING
  // ----------------------------------------------------------

  @override
  Future<XFile?> pickImage() =>
      _imageService.pickImage(source: ImageSource.gallery);

  @override
  Future<List<File>?> pickImages() => _imageService.pickMultipleImages();

  @override
  Future<XFile?> compressImage(XFile image) async {
    final compressedPath = await compute(_compressImageInIsolate, image.path);
    if (compressedPath == null) return image;
    return XFile(compressedPath);
  }

  Future<String?> _compressImageInIsolate(String imagePath) async {
    if (imagePath.isEmpty || !File(imagePath).existsSync()) return null;

    final dir = path.dirname(imagePath);
    final targetPath = path.join(
        dir, "${path.basenameWithoutExtension(imagePath)}_compressed.jpg");

    final compressedFile = await FlutterImageCompress.compressAndGetFile(
      imagePath,
      targetPath,
      quality: 75,
    );

    return compressedFile?.path;
  }

  @override
  Future<String?> compressImageInIsolate(String path) async {
    try {
      final targetPath = "${path}_compressed.jpg";
      final result = await FlutterImageCompress.compressAndGetFile(
        path,
        targetPath,
        quality: 75,
      );
      if (result == null) {
        LoggerService.logError(
          error: 'Compression failed for $path',
          reason: 'compressImageInIsolate',
        );
        return null;
      }
      return result.path;
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'Error compressing image',
      );
      return null;
    }
  }

  // ----------------------------------------------------------
  // 💬 SHEETS & DIALOGS
  // ----------------------------------------------------------

  @override
  void openSwipeTermsOfService(Widget? attachment) {
    showSwipeBottomSheet(
      Get.context!,
      height: Constants.context!.deviceHeight * 0.8,
      showCloseIcon: true,
      child: SwipeTermsOfServiceBox(attachment: attachment),
    );
  }

  @override
  void openBioInputBottomSheet(Function(String) onSaved) {
    showSwipeBottomSheet(
      Get.context!,
      showCloseIcon: true,
      child: BioInputBottomSheetBox(onSaved: onSaved),
    );
  }

  @override
  void hideKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

  @override
  void showContactUsBottomSheet() {
    showSwipeBottomSheet(
      Get.context!,
      height: 300,
      bgColor: Colors.transparent,
      canDismiss: true,
      child: ContactUsBottomSheetBox(),
    );
  }

  @override
  void openThemeBottomSheet() {
    showSwipeBottomSheet(
      Get.context!,
      height: 459.h,
      showCloseIcon: true,
      child: ThemeSettingsBottomSheetBox(),
    );
  }

  @override
  void openPreferenceSheet(
      String label, bool isProfile, Function(String savedValue) onChange) {
    showSwipeBottomSheet(
      Get.context!,
      showCloseIcon: true,
      child: PreferenceBottomSheetBox(
        isProfile: isProfile,
        label: label,
        onChange: onChange,
      ),
    );
  }

  @override
  void openDeleteAccountConfirmationSheet() {
    showSwipeBottomSheet(
      Get.context!,
      showCloseIcon: true,
      child: DeleteAccountEmailConfirmationBottomSheetBox(),
    );
  }

  @override
  void openAccountDeletionEmailField() => openDeleteAccountConfirmationSheet();

  @override
  void openLogoutDialog() {
    showSwipeBottomSheet(
      Get.context!,
      showCloseIcon: true,
      child: LogoutConfirmationBottomSheetBox(),
    );
  }

  @override
  void openPremiumPaymentTypeSelectionSheet(
    Widget paymentInfo,
    double price,
    String currency,
    Function onPayment,
  ) {
    showSwipeBottomSheet(
      Get.context!,
      height: 1.sh * .6,
      showCloseIcon: true,
      child: PremiumPaymentTypeSelectionBottomSheetBox(
        planInfoBuilder: paymentInfo,
        price: price,
        onPayment: onPayment,
        currency: currency,
      ),
    );
  }

  @override
  void eventPassPayment(
    Widget paymentInfo,
    double price,
    String currency,
    String productId,
    String receiverId,
    Function onPayment,
  ) {
    showSwipeBottomSheet(
      Get.context!,
      height: 1.sh * .6,
      showCloseIcon: true,
      child: EventPassPaymentSheet(
        planInfoBuilder: paymentInfo,
        price: price,
        currency: currency,
        productId: productId,
        receiverId: receiverId,
        onPayment: onPayment,
      ),
    );
  }

  @override
  void therapyBooking(
    Widget paymentInfo,
    double price,
    String currency,
    String productId,
    String receiverId,
    Function onPayment,
  ) {
    showSwipeBottomSheet(
      Get.context!,
      height: 1.sh * .6,
      showCloseIcon: true,
      child: BookingPlanIPaymentSheet(
        planInfoBuilder: paymentInfo,
        price: price,
        currency: currency,
        productId: productId,
        receiverId: receiverId,
        onPayment: onPayment,
      ),
    );
  }

  @override
  void showSuccessSubscriptionBox() {
    showSwipeBottomSheet(
      Get.context!,
      height: 1.sh * .52,
      showCloseIcon: true,
      topLeftChild: PaymentSuccessTopChild(),
      child: SuccessSubscriptionBottomSheetBox(),
    );
  }

  @override
  void showSuccessProfileBoostingBox() {
    showSwipeBottomSheet(
      Get.context!,
      height: 1.sh * .5,
      showCloseIcon: true,
      child: SuccessProfileBoostingBottomSheetBox(),
    );
  }

  @override
  void showCancelSubscriptionSheet() {
    showSwipeBottomSheet(
      Get.context!,
      height: 768.h,
      showCloseIcon: true,
      child: CancelSubscriptionBottomSheetBox(),
    );
  }

  @override
  void openAudioCentricBottomSheet() {
    showSwipeBottomSheet(
      Get.context!,
      showCloseIcon: true,
      child: AudioCentricBottomSheetBox(),
    );
  }

  @override
  Future<XFile?>? pickCustomFile({
    List<String>? extensions,
    FileType? fileType,
    bool isSingle = true,
  }) {
    if (isSingle) {
      return fileService.pickSingle(
        fileType: fileType,
        extensions: extensions,
      );
    }
    return null;
  }
}
