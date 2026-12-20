import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/cores/others/logger_service.dart';

import '../../../../core/api_handler/api_handler_models.dart';
import '../../../../core/api_handler/appwrite_service.dart';
import '../../../../core/utils/providers/uploading_process_provider.dart';
import 'notifier/ui_handler.dart';
import 'notifier/ui_handler_impl.dart';

final Provider<SwipeUploadService> swipeUploadServiceProvider = Provider((ref) {
  final uiHandler = ref.read(authenticationUIHandlerProvider);
  return SwipeUploadService(ref, uiHandler);
});

class SwipeUploadService {
  final UIHandler uiHandler;
  final Ref ref;

  SwipeUploadService(this.ref, this.uiHandler);

  Future uploadFile(
    List<XFile> files,
    String bucketId, {
    int? maxUploadTime,
    String? audioFileName,
  }) async {
    try {
      DateTime startTime = DateTime.now();
      Map<String, dynamic>? response =
          await AppWriteServices.appWriteUploadFile(
        filePath: files.first.path,
        bucketId: bucketId,
      );

      DateTime endTime = DateTime.now();
      Duration duration = endTime.difference(startTime);
      if (kDebugMode) {
        log.w('Upload duration: ${duration.inMilliseconds} milliseconds');
      }

      if (response != null) {
        ref.read(uploadingProvider.notifier).updateState({
          'type': UploadingProgressType.completed,
          'file_name': audioFileName ?? files.first.name,
        });
        Map<String, dynamic> responseData = {"audioTopic": audioFileName};
        responseData.addAll(response);
        return ResponseModel(
          valid: true,
          statusCode: 200,
          message: "File uploaded successfully.",
          data: responseData,
        );
      }

      return ResponseModel(
        statusCode: 400,
        message: "An Error occurred.",
      );
    } catch (e) {
      log.d(e.toString());
      ref.read(uploadingProvider.notifier).updateState({
        'type': UploadingProgressType.failed,
        'file_name': files.first.name,
        "error": e.toString(),
      });
      return ResponseModel(
        error: ErrorModel(),
        statusCode: 0,
        message: 'An error occurred.',
      );
    }
  }
}
