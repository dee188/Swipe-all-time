import 'dart:convert' show jsonDecode, utf8;
import 'dart:io' show File;
import 'dart:math';

import 'package:appwrite/appwrite.dart' as appwrite;
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_styled_toast/flutter_styled_toast.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/animations/canter_image_animation.dart';
import 'package:swipe/core/api_handler/appwrite_service.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/core/utils/constants/string_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:syncfusion_flutter_barcodes/barcodes.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wechat_camera_picker/wechat_camera_picker.dart';

extension StringX on String {
  String take(int length) =>
      this.length > length ? '${substring(0, length)}...' : this;
}

class HelperFunctions {
  HelperFunctions._();
  static final appwrite.Storage _storage =
      appwrite.Storage(AppWriteServices.client);
  static final Random _random = Random();
  static double getItemSize(double normalSize, double reduceBy) {
    return Constants.context!.isSmallDevice
        ? (normalSize - reduceBy)
        : normalSize;
  }

  static String stripHtmlIfNeeded(String html) {
    final exp = RegExp(r'<[^>]*>', multiLine: true, caseSensitive: true);
    return html.replaceAll(exp, '').trim();
  }

  static void openBottomSheetLoader(String label, String description) {
    showSwipeBottomSheet(
      Get.context!,
      canDismiss: false,
      child: BottomSheetLoaderBox(
        label: label,
        description: description,
      ),
    );
  }

  static void closeBottomSheetLoader() {
    try {
      if (Get.isBottomSheetOpen == true) {
        Navigator.of(Get.context!, rootNavigator: true).pop();
      }
    } catch (e) {
      log.d("❌ Failed to close bottom sheet loader: $e");
    }
  }

  static void openBottomSheetHandShake(
    String label,
    String description, {
    String? buttonText,
    double? height,
    Function()? onTapped,
  }) {
    showSwipeBottomSheet(
      Get.context!,
      showCloseIcon: true,
      child: BottomSheetHandShakeBox(
        label: label,
        description: description,
        buttonText: buttonText,
        onTapped: onTapped,
      ),
    );
  }

  static void showNewCustomDialog(
    BuildContext context, {
    required String message,
    bool isError = false,
    String? svgPath,
  }) {
    final overlayContext =
        Navigator.of(context, rootNavigator: true).overlay?.context;

    showDialog(
      barrierDismissible: true,
      context: context,
      builder: (BuildContext dialogContext) {
        // Store reference to dialog context
        Future.delayed(const Duration(seconds: 3), () {
          if (overlayContext != null && Navigator.canPop(Get.context!)) {
            // ignore: use_build_context_synchronously
            Navigator.of(overlayContext).pop();
          }
        });

        return Align(
          alignment: Alignment.topCenter,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: dialogContext.width * 0.95,
                  padding: EdgeInsets.all(7.sp),
                  constraints: const BoxConstraints(minHeight: 60),
                  decoration: BoxDecoration(
                    color: (isError
                            ? ThemeColors.redColor
                            : dialogContext.primaryColor)
                        .withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Container(
                    padding: EdgeInsets.all(8.sp),
                    decoration: BoxDecoration(
                      color: isError
                          ? ThemeColors.redColor
                          : dialogContext.primaryColor,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          svgPath ?? "assets/svgs/notify.svg",
                          height: 20.sp,
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                        addHorizontalSpacing(10),
                        Expanded(
                          child: CustomText(
                            text: message,
                            weight: FontWeight.w500,
                            color: Colors.white,
                            textDecoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static void showStyledToast({
    required BuildContext context,
    required String message,
    bool isError = false,
    String? svgPath,
  }) {
    showToastWidget(
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 1.sw * 0.95,
            padding: EdgeInsets.all(7.sp),
            constraints: BoxConstraints(minHeight: 60),
            decoration: BoxDecoration(
              color:
                  (isError ? ThemeColors.redColor : Get.context!.primaryColor)
                      .withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Container(
              padding: EdgeInsets.all(5.sp),
              decoration: BoxDecoration(
                color:
                    isError ? ThemeColors.redColor : Get.context!.primaryColor,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(
                    svgPath ?? "assets/svgs/notify.svg",
                    height: 20,
                    colorFilter: ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                  addHorizontalSpacing(10),
                  Expanded(
                    child: CustomText(
                      text: message,
                      weight: FontWeight.w500,
                      // size: 1,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      context: Get.context,
      animation: StyledToastAnimation.scale,
      reverseAnimation: StyledToastAnimation.fade,
      position: StyledToastPosition.top,
      dismissOtherToast: true,
      animDuration: Duration(milliseconds: 800),
      duration: Duration(seconds: 4),
      curve: Curves.elasticOut,
      reverseCurve: Curves.bounceIn,
    );
  }

  static String formatCustomDate(DateTime dateTime) {
    final dayFormat = DateFormat('EEE'); // Short weekday (e.g., MON)
    final monthFormat = DateFormat('MMM'); // Short month (e.g., SEP)
    final day = dateTime.day;
    final timeFormat = DateFormat(
        'h:mm a'); // Time in 12-hour format with AM/PM (e.g., 5:30 PM)
    final timeZone = 'GMT'; // Fixed GMT timezone

    return '${dayFormat.format(dateTime).toUpperCase()}, ${monthFormat.format(dateTime).toUpperCase()} $day - ${timeFormat.format(dateTime)} $timeZone';
  }

  static String formatEventDateShort(DateTime? date) {
    if (date == null) return "No date";

    const weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec"
    ];

    return "${weekdays[date.weekday - 1].toUpperCase()}, "
        "${months[date.month - 1].toUpperCase()} ${date.day}";
  }

  static String formatEventTime(String? time) {
    if (time == null || time.isEmpty) return "No time";
    final parts = time.split(":");
    int hour = int.tryParse(parts[0]) ?? 0;
    int minute = int.tryParse(parts[1]) ?? 0;

    final period = hour >= 12 ? "PM" : "AM";
    hour = hour % 12;
    if (hour == 0) hour = 12;

    return "$hour:${minute.toString().padLeft(2, '0')} $period";
  }

  static SfBarcodeGenerator drawBarcode(String value) {
    return SfBarcodeGenerator(
      value: value,
      barColor: Get.context!.blackColor,
      // symbology: QRCode(),
      // showValue: true,
    );
  }

  static String formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      // Today
      if (difference.inMinutes < 1) {
        return "Just now";
      } else if (difference.inMinutes < 60) {
        return "${difference.inMinutes} mins ago";
      } else {
        return "${difference.inHours} hours ago";
      }
    } else if (difference.inDays == 1) {
      // Yesterday
      return "Yesterday";
    } else {
      // Older dates
      final day = DateFormat('d').format(dateTime);
      final suffix = getDaySuffix(dateTime.day);
      final monthYear = DateFormat('MMMM, yy').format(dateTime);
      return "$day$suffix $monthYear";
    }
  }

  static String notificationDateFormater(DateTime dateTime) {
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    DateTime inputDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    Duration difference = today.difference(inputDate);

    String timeString =
        DateFormat('h:mm a').format(dateTime); // Format time as 9:42 AM

    if (difference.inDays == 0) {
      return "Today at $timeString";
    } else if (difference.inDays == 1) {
      return "Yesterday at $timeString";
    } else if (difference.inDays < 7) {
      return "${DateFormat('EEEE').format(dateTime)} at $timeString"; // "Wednesday at 9:42 AM"
    } else if (difference.inDays < 14) {
      return "Last ${DateFormat('EEEE').format(dateTime)} at $timeString"; // "Last Wednesday at 9:42 AM"
    } else {
      return formatDate(dateTime);
    }
  }

  static String getDaySuffix(int day) {
    if (day >= 11 && day <= 13) {
      return "th";
    }
    switch (day % 10) {
      case 1:
        return "st";
      case 2:
        return "nd";
      case 3:
        return "rd";
      default:
        return "th";
    }
  }

  static Future<String?> downloadFile({
    required String fileId,
    required String fileName,
    Function(int received, int total)? onProgress,
  }) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final filePath = "${directory.path}/$fileName";

      log.d(
          "📥 Downloading from bucket: ${ApiConstants.profileBucketId} file: $fileId");

      // Get file bytes from Appwrite
      final fileBytes = await _storage.getFileDownload(
        bucketId: ApiConstants.profileBucketId,
        fileId: fileId,
      );

      // Save locally
      final file = File(filePath);
      await file.writeAsBytes(fileBytes);

      log.d("✅ File saved to: $filePath");
      return filePath;
    } on appwrite.AppwriteException catch (e) {
      log.e("❌ Appwrite download failed: ${e.message} (${e.code})");
      return null;
    } catch (e) {
      log.e("❌ Unexpected download error: $e");
      return null;
    }
  }

  static String getMonthDay(String dateString) {
    try {
      DateTime date = DateTime.parse(dateString);
      return "${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    } catch (e) {
      return "";
    }
  }

  /// Returns a human-readable format.
  /// Example: "1995-09-01" -> "Sep 01"
  static String getMonthDayReadable(String dateString) {
    try {
      DateTime date = DateTime.parse(dateString);
      return DateFormat("MMM dd").format(date);
    } catch (e) {
      return "";
    }
  }

  static String getRandomImageUrl() {
    int randomIndex =
        _random.nextInt(imageUrls.length); // 0 to imageUrls.length - 1
    return imageUrls[randomIndex];
  }

  static Future<AssetEntity?>? openCameraRecord(BuildContext context) async {
    final AssetEntity? entity = await CameraPicker.pickFromCamera(
      context,
      locale: Locale("en"),
      pickerConfig: const CameraPickerConfig(
        enableAudio: true,
        enableRecording: true,
        enableTapRecording: true,
      ),
    );

    return entity;
  }

  static Future<void> openLink({required String link}) async {
    final Uri urlApp = Uri.parse(link);
    // final Uri urlApp = Uri.parse("twitter://user?screen_name=$username");
    final Uri urlWeb = Uri.parse(link);
    // final Uri urlWeb = Uri.parse("https://x.com/$username");

    if (await canLaunchUrl(urlApp)) {
      await launchUrl(urlApp);
    } else {
      await launchUrl(urlWeb, mode: LaunchMode.externalApplication);
    }
  }

  static bool isPostalCode(String input) {
    List<RegExp> postalCodePatterns = [
      RegExp(r'^\d{5}(-\d{4})?$'), // USA
      RegExp(r'^[A-Za-z]\d[A-Za-z] ?\d[A-Za-z]\d$'), // Canada
      RegExp(r'^[A-Z]{1,2}\d[A-Z\d]? ?\d[A-Z]{2}$'), // UK
      RegExp(r'^\d{6}$'), // India
    ];

    return postalCodePatterns.any((pattern) => pattern.hasMatch(input));
  }

  static String getFileUrl({
    required String fileId,
    required String bucketId,
  }) {
    final projectId = ApiConstants.projectId;

    final baseUrl = "${Endpoints.appWriteUrl}/storage/buckets/$bucketId/files";

    if (fileId.isEmpty) {
      return "$baseUrl/view?project=$projectId";
    }

    return "$baseUrl/$fileId/preview?project=$projectId&width=800";
  }

  static void showPageLoader(BuildContext cxt) {
    showCustomDialog(
      cxt,
      allowDismissal: false,
      child: RotatingImageLoader(
        imagePath: AppImage.loader,
        size: 50,
      ),
    );
  }

  static void showUploadingProgress() {
    final context = Constants.genRef!.read(globalBuildContextProvider);
    showCustomDialog(
      context!,
      allowDismissal: false,
      child: UploadingProgressBox(),
    );
  }

  static String extractFileId(String url) {
    final regex = RegExp(r'/files/([^/]+)/view');
    final match = regex.firstMatch(url);
    return match?.group(1) ?? '';
  }

  static double calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const double R = 6371; // Radius of Earth in km
    double dLat = _degToRad(lat2 - lat1);
    double dLon = _degToRad(lon2 - lon1);

    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degToRad(lat1)) *
            cos(_degToRad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return R * c; // Distance in km
  }

  static double _degToRad(double deg) {
    return deg * pi / 180;
  }

  // Method to generate a unique cache file path based on the original file
  static String getCompressedFileName(String originalFile) {
    final fileName = path.basenameWithoutExtension(originalFile);
    final extension =
        path.extension(originalFile); // Get the original extension
    if (extension.isEmpty) {
      return 'compressed_${originalFile.split("files").last.replaceAll("/", "_")}'; // If no extension, just use the name without extension
    }
    return 'compressed_$fileName$extension'; // Preserve the original extension
  }

  static void showImagePopup(BuildContext context, String imagePath) {
    OverlayEntry? overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => Positioned.fill(
        child: Center(
          child: ImagePopupAnimation(
            imagePath: imagePath,
            onComplete: () {
              overlayEntry?.remove();
            },
          ),
        ),
      ),
    );

    Overlay.of(context).insert(overlayEntry);
  }

  static String convertCmToHeight(num cm) {
    double totalInches = cm / 2.54;
    int feet = totalInches ~/ 12; // Integer division for feet
    int inches = (totalInches % 12).round(); // Remaining inches

    return "$feet’$inches”";
  }

  static bool isValidDate(String date) {
    final RegExp regex =
        RegExp(r'^(0[1-9]|[12][0-9]|3[01])/(0[1-9]|1[0-2])/([0-9]{4})$');

    if (!regex.hasMatch(date)) return false;

    try {
      final parts = date.split('/');
      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);

      final parsedDate = DateTime(year, month, day);
      return parsedDate.day == day &&
          parsedDate.month == month &&
          parsedDate.year == year;
    } catch (e) {
      return false;
    }
  }

  static Future<void> shareItem({
    required bool isFile,
    String? item,
    XFile? file,
    String? description,
  }) async {
    if (isFile) {
      _shareFile(file, description);
    } else {
      _shareText(item, description);
    }
  }

  static Future<void> _shareFile(XFile? file, String? description) async {
    if (file != null && file.path.isNotEmpty) {
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [file],
          text: description,
        ),
      );

      if (result.status == ShareResultStatus.success) {
        ToastNotification.showSimpleNotification(
          title: "File shared successfully.",
        );
      }
    } else {
      ToastNotification.showSimpleNotification(
        title: "Invalid operation: file cannot be null or empty.",
      );
    }
  }

  static Future<void> _shareText(String? item, String? description) async {
    if (item != null && item.isNotEmpty) {
      await SharePlus.instance.share(
        ShareParams(
          text: item,
          subject: description,
        ),
      );
    } else {
      ToastNotification.showSimpleNotification(
        title: "Item attribute cannot be empty.",
      );
    }
  }

  static const String _chars =
      "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ";

  static bool isTabletDevice(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final shortestSide = size.shortestSide;
    return shortestSide >= 600; // tablets are usually 7+ inches
  }

  static String encodeString(String hexString) {
    final value = BigInt.parse(hexString, radix: 16);
    final base = BigInt.from(_chars.length);
    String result = '';

    BigInt current = value;
    if (current == BigInt.zero) return _chars[0];

    while (current > BigInt.zero) {
      result = _chars[(current % base).toInt()] + result;
      current = current ~/ base;
    }

    return result;
  }

  static String decodeString(String encoded) {
    final base = BigInt.from(_chars.length);
    BigInt result = BigInt.zero;

    for (int i = 0; i < encoded.length; i++) {
      final index = _chars.indexOf(encoded[i]);
      if (index == -1) {
        throw FormatException("Invalid Base62 character: ${encoded[i]}");
      }
      result = result * base + BigInt.from(index);
    }

    return result.toRadixString(16); // back to hex string
  }

  static String generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)])
        .join();
  }

  static String sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  static String getUserAddress({required String address}) {
    log.d(":::The address is :::: $address");
    final parts = extractCityAndState(address);
    return "${parts["city"]}, ${parts["state"]}";
  }

  static Map<String, String?> extractCityAndState(String address) {
    List<String> parts = address.split(',').map((e) => e.trim()).toList();

    // If Nigerian format (with plus codes like "FGPJ+PGX")
    if (parts.isNotEmpty && parts[0].contains('+')) {
      // Nigerian address pattern
      String? city;
      String? state;

      if (parts.length >= 3) {
        city = parts[1].split(' ').first;
        state = parts[2];
      }

      return {
        'city': city,
        'state': state,
      };
    }

    // For UK or more general address (assuming city is second last, state or postcode is last)
    if (parts.length >= 2) {
      String? city = parts[parts.length - 2];
      String? state = parts[parts.length - 1];
      return {
        'city': city,
        'state': state,
      };
    }

    // fallback
    return {
      'city': null,
      'state': null,
    };
  }

  static String? encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((MapEntry<String, String> e) =>
            '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }
// ···

  static Future<void> sendMail({
    required String to,
    required String subject,
    String? body,
  }) async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: to,
      query: encodeQueryParameters(<String, String>{
        'subject': subject,
        'body': body ?? '',
      }),
    );

    launchUrl(emailLaunchUri);
  }

  static Future<File?> uint8ListToFile(Uint8List? bytes,
      {String? filename}) async {
    if (bytes == null) return null;

    try {
      // Get temporary directory path
      final tempDir = await getTemporaryDirectory();

      // Create a file name if not provided
      final fileName =
          filename ?? '${DateTime.now().millisecondsSinceEpoch}.jpg';

      // Create the file path
      final filePath = '${tempDir.path}/$fileName';

      // Write bytes to file
      final file = File(filePath);
      await file.writeAsBytes(bytes);

      return file;
    } catch (e) {
      log.d('Error converting Uint8List to File: $e');
      return null;
    }
  }

  static late List<Uint8List> frames;

  static Future loadImages() async {
    frames = [];
    for (int i = 0; i < 296; i++) {
      final String frameName =
          'assets/frames_webp/frame_${i.toString().padLeft(5, '0')}.webp';
      final ByteData data = await rootBundle.load(frameName);
      frames.add(data.buffer.asUint8List());
    }
  }

  /// Helper function to parse message value from API response
  static String? parseResponseMessage(dynamic message) {
    if (message == null) return null;
    String messageStr = message.toString().trim();
    try {
      if (messageStr.startsWith('[') && messageStr.endsWith(']')) {
        final decoded = jsonDecode(messageStr);
        if (decoded is List && decoded.every((e) => e is String)) {
          return decoded.join('\n');
        }
      }
      return messageStr.replaceAll(RegExp(r'^\[|\]$'), '');
    } catch (e) {
      return messageStr.replaceAll(RegExp(r'^\[|\]$'), '');
    }
  }
}
