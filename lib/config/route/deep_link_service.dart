import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:get/get.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/route/deep_link_request_model.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/phone_verify.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:uuid/uuid.dart';

class DeepLinkingHandler {
  // --- Constants & Controllers ---
  static const String _defaultImageURL =
      '${Endpoints.appWriteUrl}/buckets/67a71514000fa788931f/files/6826ea6ca82111ba72ac/view?project=679584d30024fe26ba67';

  static final StreamController<String> _controllerData =
      StreamController<String>();
  static StreamSubscription<Map>? streamSubscription;

  // --- Branch Universal Object and Link Properties ---
  static late BranchUniversalObject _buo;
  static late BranchLinkProperties _linkProperties;

  // Track if we already handled one deep link this launch
  static bool _handledThisLaunch = false;

  // --- Initialization ---
  static void init() {
    _listenToDynamicLinks();
  }

  static Future<void> _listenToDynamicLinks() async {
    streamSubscription = FlutterBranchSdk.listSession().listen(
      (data) async {
        log.d('Received DeepLink Data: $data');
        _controllerData.sink.add(data.toString());

        if (data['+clicked_branch_link'] == true && !_handledThisLaunch) {
          _handledThisLaunch = true;
          _handleDeeplinkData(data);
        }
      },
      onError: (error) => log.e('DeepLink Error: $error'),
    );
  }

  // --- Deep Link Data Builder ---
  static void _initDeepLinkData(DeepLinkRequestModel request) {
    final metadata = BranchContentMetaData()
      ..addCustomMetadata('linkInfo', request.toJson().toString());

    final String uuid = const Uuid().v4();
    _buo = BranchUniversalObject(
      canonicalIdentifier: 'soulswipe_$uuid',
      title: request.title,
      imageUrl: request.imageUrl ?? _defaultImageURL,
      contentDescription: request.description,
      contentMetadata: metadata,
      publiclyIndex: true,
      locallyIndex: true,
      expirationDateInMilliSec:
          DateTime.now().add(const Duration(days: 365)).millisecondsSinceEpoch,
    );

    _linkProperties = BranchLinkProperties(
      stage: 'new share',
      campaign: 'campaign',
      tags: ['one', 'two', 'three'],
    )
      ..addControlParam('\$uri_redirect_mode', '1')
      ..addControlParam('\$ios_nativelink', false)
      ..addControlParam('\$match_duration', 7200);
  }

  // --- Link Generators ---
  static Future<String?> generateLink(
    BuildContext context, {
    required DeepLinkRequestModel request,
  }) async {
    _initDeepLinkData(request);

    final response = await FlutterBranchSdk.getShortUrl(
      buo: _buo,
      linkProperties: _linkProperties,
    );

    if (response.success) {
      log.d("Generated Link: ${response.result}");
      return response.result;
    } else {
      ToastNotification.showSimpleNotification(
        title: 'Error: ${response.errorCode} - ${response.errorMessage}',
      );
      return null;
    }
  }

  static Future<void> generateQrCode(
    BuildContext context, {
    required DeepLinkRequestModel request,
  }) async {
    _initDeepLinkData(request);

    final response = await FlutterBranchSdk.getQRCodeAsImage(
      buo: _buo,
      linkProperties: _linkProperties,
      qrCode: BranchQrCode(
        primaryColor: Colors.black,
        centerLogoUrl: _defaultImageURL,
        backgroundColor: Colors.white,
        imageFormat: BranchImageFormat.PNG,
      ),
    );

    if (response.success) {
      log.d("QR Code Link: ${response.result}");
    } else {
      ToastNotification.showSimpleNotification(
        title: 'Error: ${response.errorCode} - ${response.errorMessage}',
      );
    }
  }

  static Future<void> shareLink(
    BuildContext context, {
    required DeepLinkRequestModel request,
  }) async {
    _initDeepLinkData(request);

    final response = await FlutterBranchSdk.showShareSheet(
      buo: _buo,
      linkProperties: _linkProperties,
      messageText: request.description,
    );

    Constants.genRef?.read(globalBuildContextProvider.notifier).state = context;
    log.d('SHARE LINK RES : $response');
    if (response.success) {
      ToastNotification.showSimpleNotification(
        title: '${request.type} shared successfully',
      );
    } else {
      ToastNotification.showSimpleNotification(
        title: 'Share Error: ${response.errorCode} - ${response.errorMessage}',
      );
    }
  }

  // --- Parsing Helpers ---
  static Map<String, dynamic> _parseStringToMap(String input) {
    input = input.trim();
    if (input.startsWith('{') && input.endsWith('}')) {
      input = input.substring(1, input.length - 1);
    }

    return {
      for (var entry in input.split(', '))
        if (entry.contains(': '))
          entry.split(': ')[0].trim(): entry.split(': ')[1].trim(),
    };
  }

  static DeepLinkRequestModel? _parseDeepLinkModel(Map rawData) {
    final String? dirty = rawData['linkInfo'];
    if (dirty == null) return null;

    final cleanedMap = _parseStringToMap(dirty);

    return DeepLinkRequestModel.fromJson(
      cleanedMap.map((key, value) => MapEntry(key.toString(), value)),
    );
  }

  // --- Handler ---
  static void _handleDeeplinkData(Map data) {
    if (data['linkInfo'] == null) {
      log.d("No linkInfo found in deep link payload, skipping.");
      return;
    }

    late final DeepLinkRequestModel linkInfo;
    try {
      final dynamic linkData = data['linkInfo'];
      linkInfo = (linkData is String)
          ? _parseDeepLinkModel(data)!
          : DeepLinkRequestModel.fromJson(json.decode(jsonEncode(linkData)));
    } catch (e, s) {
      log.e("Failed to parse deep link data: $e", stackTrace: s);
      return;
    }

    // Only proceed if user is logged in
    final userId = HiveStorage.userId;
    if (userId == null) {
      log.w("Deep link ignored: user not logged in.");
      return;
    }

    // Defer navigation until after splash has rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.microtask(() {
        final ref = Constants.genRef!;
        ref.read(phoneVerificationProvider.notifier).authenticateUser();
        ref.read(textControllersProvider.notifier).initializeStartups();

        HelperFunctions.showPageLoader(Get.context!);

        Get.offAllNamed(Routes.dashboardScreen);

        Future.delayed(const Duration(milliseconds: 300), () {
          switch (linkInfo.type) {
            case "EVENT":
              Get.toNamed(Routes.eventDeepDetailsScreen,
                  arguments: {'eventId': linkInfo.id});
              break;
            case "GOAL":
              Get.toNamed(Routes.goalDetailsScreen,
                  arguments: {'goalId': linkInfo.id});
              break;
            default:
              log.w("Unknown link type: ${linkInfo.type}");
          }
        });
      });
    });
  }
}
// import 'dart:async';
// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
// import 'package:get/get.dart';
// import 'package:swipe/config/route/app_router.dart';
// import 'package:swipe/config/route/deep_link_request_model.dart';
// import 'package:swipe/core/api_handler/endpoints.dart';
// import 'package:swipe/core/utils/core_utils_exporter.dart';
// import 'package:swipe/core/utils/providers/contants.dart';
// import 'package:swipe/core/utils/toast_service.dart';
// import 'package:swipe/cores/others/local_storage.dart';
// import 'package:swipe/cores/others/logger_service.dart';
// import 'package:swipe/modules/authentication/others/onboarding/riverpod/phone_verify.dart';
// import 'package:swipe/modules/authentication/others/shared/riverpod/text_controllers.dart';
// import 'package:uuid/uuid.dart';

// class DeepLinkingHandler {
//   // --- Constants & Controllers ---
//   static const String _defaultImageURL =
//       '${Endpoints.appWriteUrl}/buckets/67a71514000fa788931f/files/6826ea6ca82111ba72ac/view?project=679584d30024fe26ba67';

//   static final StreamController<String> _controllerData =
//       StreamController<String>();
//   static StreamSubscription<Map>? streamSubscription;

//   // --- Branch Universal Object and Link Properties ---
//   static late BranchUniversalObject _buo;
//   static late BranchLinkProperties _linkProperties;

//   // --- Initialization ---
//   static void init() {
//     _listenToDynamicLinks();
//   }

//   static Future<void> _listenToDynamicLinks() async {
//     streamSubscription = FlutterBranchSdk.listSession().listen(
//       (data) async {
//         log.d('Received DeepLink Data: $data');
//         _controllerData.sink.add(data.toString());

//         if (data['+clicked_branch_link'] == true) {
//           _handleDeeplinkData(data);
//         }
//       },
//       onError: (error) => log.d('DeepLink Error: $error'),
//     );
//   }

//   // --- Deep Link Data Builder ---
//   static void _initDeepLinkData(DeepLinkRequestModel request) {
//     final metadata = BranchContentMetaData()
//       ..addCustomMetadata('linkInfo', request.toJson().toString());

//     final String uuid = const Uuid().v4();
//     _buo = BranchUniversalObject(
//       canonicalIdentifier: 'soulswipe_$uuid',
//       title: request.title,
//       imageUrl: request.imageUrl ?? _defaultImageURL,
//       contentDescription: request.description,
//       contentMetadata: metadata,
//       publiclyIndex: true,
//       locallyIndex: true,
//       expirationDateInMilliSec:
//           DateTime.now().add(const Duration(days: 365)).millisecondsSinceEpoch,
//     );

//     _linkProperties = BranchLinkProperties(
//       stage: 'new share',
//       campaign: 'campaign',
//       tags: ['one', 'two', 'three'],
//     )
//       ..addControlParam('\$uri_redirect_mode', '1')
//       ..addControlParam('\$ios_nativelink', false)
//       ..addControlParam('\$match_duration', 7200);
//   }

//   // --- Link Generators ---
//   static Future<String?> generateLink(
//     BuildContext context, {
//     required DeepLinkRequestModel request,
//   }) async {
//     _initDeepLinkData(request);

//     final response = await FlutterBranchSdk.getShortUrl(
//       buo: _buo,
//       linkProperties: _linkProperties,
//     );

//     if (response.success) {
//       log.d("Generated Link: ${response.result}");
//       return response.result;
//     } else {
//       ToastNotification.showSimpleNotification(
//         title: 'Error: ${response.errorCode} - ${response.errorMessage}',
//       );
//       return null;
//     }
//   }

//   static Future<void> generateQrCode(
//     BuildContext context, {
//     required DeepLinkRequestModel request,
//   }) async {
//     _initDeepLinkData(request);

//     final response = await FlutterBranchSdk.getQRCodeAsImage(
//       buo: _buo,
//       linkProperties: _linkProperties,
//       qrCode: BranchQrCode(
//         primaryColor: Colors.black,
//         centerLogoUrl: _defaultImageURL,
//         backgroundColor: Colors.white,
//         imageFormat: BranchImageFormat.PNG,
//       ),
//     );

//     if (response.success) {
//       log.d("QR Code Link: ${response.result}");
//     } else {
//       ToastNotification.showSimpleNotification(
//         title: 'Error: ${response.errorCode} - ${response.errorMessage}',
//       );
//     }
//   }

//   static Future<void> shareLink(
//     BuildContext context, {
//     required DeepLinkRequestModel request,
//   }) async {
//     _initDeepLinkData(request);

//     final response = await FlutterBranchSdk.showShareSheet(
//       buo: _buo,
//       linkProperties: _linkProperties,
//       messageText: request.description,
//     );

//     Constants.genRef?.read(globalBuildContextProvider.notifier).state = context;

//     if (response.success) {
//       ToastNotification.showSimpleNotification(
//         title: '${request.type} shared successfully',
//       );
//     } else {
//       ToastNotification.showSimpleNotification(
//         title: 'Share Error: ${response.errorCode} - ${response.errorMessage}',
//       );
//     }
//   }

//   // --- Parsing Helpers ---
//   static Map<String, dynamic> _parseStringToMap(String input) {
//     input = input.trim();
//     if (input.startsWith('{') && input.endsWith('}')) {
//       input = input.substring(1, input.length - 1);
//     }

//     return {
//       for (var entry in input.split(', '))
//         if (entry.contains(': '))
//           entry.split(': ')[0].trim(): entry.split(': ')[1].trim(),
//     };
//   }

//   static DeepLinkRequestModel? _parseDeepLinkModel(Map rawData) {
//     final String dirty = rawData['linkInfo'];
//     final cleanedMap = _parseStringToMap(dirty);

//     return DeepLinkRequestModel.fromJson(
//       cleanedMap.map((key, value) => MapEntry(key.toString(), value)),
//     );
//   }

//   // --- Handler ---
//   static void _handleDeeplinkData(Map data) {
//     final dynamic linkData = data['linkInfo'];
//     late final DeepLinkRequestModel linkInfo;

//     try {
//       linkInfo = (linkData is String)
//           ? _parseDeepLinkModel(data)!
//           : DeepLinkRequestModel.fromJson(json.decode(jsonEncode(linkData)));
//     } catch (e) {
//       log.e("Failed to parse deep link data: $e");
//       return;
//     }

//     final ref = Constants.genRef!;
//     Future.microtask(() {
//       ref.read(phoneVerificationProvider.notifier).authenticateUser();
//       ref.read(textControllersProvider.notifier).initializeStartups();
//     });

//     HelperFunctions.showPageLoader(Get.context!);

//     final userId = HiveStorage.userId;
//     if (userId == null) return;

//     Get.offAllNamed(Routes.dashboardScreen);

//     Future.delayed(const Duration(milliseconds: 100), () {
//       switch (linkInfo.type) {
//         case "EVENT":
//           Get.toNamed(Routes.eventDeepDetailsScreen,
//               arguments: {'eventId': linkInfo.id});
//           break;
//         case "GOAL":
//           Get.toNamed(Routes.goalDetailsScreen,
//               arguments: {'goalId': linkInfo.id});
//           break;
//         default:
//           log.w("Unknown link type: ${linkInfo.type}");
//       }
//     });
//   }
// }
