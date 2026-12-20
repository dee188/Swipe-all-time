import 'dart:convert';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/api_handler_models.dart';
import 'package:swipe/core/api_handler/appwrite_service.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/upload.dart';

final uploadProvider = StateNotifierProvider<UploadNotifier, void>(
  (ref) {
    return UploadNotifier(ref);
  },
);

class UploadNotifier extends StateNotifier<void> {
  UploadNotifier(this.ref) : super(null);

  final Ref ref;

  Future<Map<String, dynamic>?> uploadFile({
    required List<XFile> files,
    required String bucketId,
    String? audioFileName,
  }) async {
    log.d(":::::The audio file name ::: $audioFileName ");
    try {
      final ResponseModel response =
          await ref.read(swipeUploadServiceProvider).uploadFile(
                files,
                bucketId,
                audioFileName: audioFileName,
              );
      log.d("Uploading Response ${jsonEncode(response.data)}");
      //
      if (response.valid) {
        return response.data;
      }
    } catch (e) {
      log.e("Error uploading file : ${e.toString()}");
      return null;
    } finally {}
    return null;
  }

  Future<Map<String, dynamic>?> uploadToAppWrite({
    required List<XFile> files,
    required String bucketId,
  }) async {
    try {
      if (files.isEmpty) {
        log.e("❌ No files provided for upload.");
        return null;
      }

      final file = files.first;
      log.i("📤 Uploading file: ${file.path}");

      // Step 1: Compress image if it's an image
      String pathToUpload = file.path;
      if (file.path.toLowerCase().endsWith('.jpg') ||
          file.path.toLowerCase().endsWith('.jpeg') ||
          file.path.toLowerCase().endsWith('.png')) {
        final compressed = await _compressImage(file.path);
        if (compressed != null) {
          pathToUpload = compressed.path;
          log.i("✅ Image compressed: ${compressed.path}");
        }
      }

      // Step 2: Upload to Appwrite
      final res = await AppWriteServices.appWriteUploadFile(
        filePath: pathToUpload,
        bucketId: bucketId,
      );

      if (res == null) {
        log.e("❌ File upload failed.");
        return null;
      }

      log.d("📥 Upload result: $res");
      return res;
    } catch (e, s) {
      log.e("Upload error: $e", stackTrace: s);
      return null;
    }
  }

  Future<Map<String, dynamic>?> updateToAppWrite({
    required List<XFile> files,
    required String bucketId,
    required String fileId,
  }) async {
    try {
      if (files.isEmpty) {
        log.e("❌ No files provided for upload.");
        return null;
      }

      final file = files.first;
      log.i("📤 Uploading file: ${file.path}");

      // Step 1: Compress image if it's an image
      String pathToUpload = file.path;
      if (file.path.toLowerCase().endsWith('.jpg') ||
          file.path.toLowerCase().endsWith('.jpeg') ||
          file.path.toLowerCase().endsWith('.png')) {
        final compressed = await _compressImage(file.path);
        if (compressed != null) {
          pathToUpload = compressed.path;
          log.i("✅ Image compressed: ${compressed.path}");
        }
      }

      // Step 2: Upload to Appwrite
      final res = await AppWriteServices.appWriteUpdateUploadFile(
        filePath: pathToUpload,
        bucketId: bucketId,
        fileId: fileId,
      );

      if (res == null) {
        log.e("❌ File upload failed.");
        return null;
      }

      log.d("📥 Upload result: $res");
      return res;
    } catch (e, s) {
      log.e("Upload error: $e", stackTrace: s);
      return null;
    }
  }

  /// Private helper to compress images before upload
  Future<XFile?> _compressImage(String path) async {
    try {
      final compressedPath = "${path}_compressed.jpg";
      final result = await FlutterImageCompress.compressAndGetFile(
        path,
        compressedPath,
        quality: 75,
      );
      return result != null ? XFile(result.path) : null;
    } catch (e) {
      log.e("Compression failed: $e");
      return null;
    }
  }
}
