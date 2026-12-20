import 'dart:io';
import 'dart:typed_data';

import 'package:appwrite/appwrite.dart' as appwrite;
import 'package:dio/dio.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:swipe/core/api_handler/appwrite_service.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/local_data/cache_manager.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:uuid/uuid.dart';

final localImageServiceProvider = Provider<LocalImageService>((ref) {
  return LocalImageService(
    imagePicker: ImagePicker(),
    dio: Dio(),
    cacheManager: ref.read(cacheManagerProvider),
  );
});

class LocalImageService {
  final ImagePicker _imagePicker;
  final Dio _dio;
  final MyCacheManager _cacheManager;

  LocalImageService({
    required ImagePicker imagePicker,
    required Dio dio,
    required MyCacheManager cacheManager,
  })  : _imagePicker = imagePicker,
        _dio = dio,
        _cacheManager = cacheManager;

  static final appwrite.Storage _storage =
      appwrite.Storage(AppWriteServices.client);

  /// Pick an image from the gallery or camera.
  Future<XFile?> pickImage({required ImageSource source}) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(source: source);
      if (pickedFile != null) {
        return pickedFile;
      }
    } catch (e) {
      log.d("Error picking image: $e");
    }
    return null;
  }

  Future<List<File>> pickMultipleImages() async {
    try {
      final List<XFile> pickedFile = await _imagePicker.pickMultiImage();
      return pickedFile
          .map(
            (e) => File(e.path),
          )
          .toList();
    } catch (e) {
      log.d(e);
    }
    return [];
  }

  /// Compress an image to reduce its size.
  ///
  // Future<XFile> compressImage({
  //   Uint8List? image,
  //   String? imagePath,
  //   filName,
  //   required bool isPath,
  // }) async {
  //   try {
  //     final tempDir = await getTemporaryDirectory();
  //     final uniqueId = Uuid().v4();
  //     final outputPath = '${tempDir.path}/${filName ?? uniqueId}.webp';

  //     late String inputPath;

  //     if (isPath) {
  //       if (imagePath == null) {
  //         throw ArgumentError("Image path cannot be null when isPath is true.");
  //       }
  //       if (imagePath.endsWith(".webp")) {
  //         return XFile(
  //           imagePath,
  //           name: filName ?? uniqueId,
  //         );
  //       }
  //       inputPath = imagePath;
  //     } else {
  //       if (image == null) {
  //         throw ArgumentError(
  //             "Image bytes cannot be null when isPath is false.");
  //       }
  //       final tempFile = File('${tempDir.path}/temp_image_$uniqueId.jpg');
  //       await tempFile.writeAsBytes(image);
  //       inputPath = tempFile.path;
  //     }

  //     final compressedPhoto = await FlutterImageCompress.compressAndGetFile(
  //       inputPath,
  //       outputPath,
  //       quality: isPath ? 60 : 80,
  //       format: CompressFormat.png,
  //     );

  //     if (compressedPhoto == null) {
  //       throw Exception("Image compression failed: compressedPhoto is null");
  //     }

  //     // Log size details
  //     final originalSizeKB = isPath
  //         ? (File(imagePath!).lengthSync() / 1024).toStringAsFixed(2)
  //         : (image!.lengthInBytes / 1024).toStringAsFixed(2);
  //     final compressedSizeKB =
  //         (File(compressedPhoto.path).lengthSync() / 1024).toStringAsFixed(2);

  //     log.d(":::::Original Image Size: $originalSizeKB KB");
  //     log.d(":::::Compressed Image Size: $compressedSizeKB KB");
  //     log.d(":::::Compressed Image Size: ${compressedPhoto.path}");
  //     return compressedPhoto;
  //   } catch (e) {
  //     log.d("Error during image compression: $e");
  //     rethrow;
  //   }
  // }
  Future<XFile> compressImage({
    Uint8List? image,
    String? imagePath,
    String? fileName,
    required bool isPath,
    String outputFormat = "webp",
  }) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final uniqueId = const Uuid().v4();

      // 🔹 Choose correct extension & format
      late CompressFormat format;
      late String extension;

      switch (outputFormat.toLowerCase()) {
        case "png":
          format = CompressFormat.png;
          extension = "png";
          break;
        case "jpg":
        case "jpeg":
          format = CompressFormat.jpeg;
          extension = "jpg";
          break;
        default:
          format = CompressFormat.webp;
          extension = "webp";
      }

      final outputPath = '${tempDir.path}/${fileName ?? uniqueId}.$extension';
      late String inputPath;

      if (isPath) {
        if (imagePath == null) {
          throw ArgumentError("Image path cannot be null when isPath is true.");
        }
        if (imagePath.endsWith(".$extension")) {
          return XFile(
            imagePath,
            name: fileName ?? uniqueId,
          );
        }
        inputPath = imagePath;
      } else {
        if (image == null) {
          throw ArgumentError(
              "Image bytes cannot be null when isPath is false.");
        }
        final tempFile = File('${tempDir.path}/temp_image_$uniqueId.jpg');
        await tempFile.writeAsBytes(image);
        inputPath = tempFile.path;
      }

      final compressedPhoto = await FlutterImageCompress.compressAndGetFile(
        inputPath,
        outputPath,
        quality: isPath ? 60 : 80,
        format: format,
      );

      if (compressedPhoto == null) {
        throw Exception("Image compression failed: compressedPhoto is null");
      }

      // Log size details
      final originalSizeKB = isPath
          ? (File(imagePath!).lengthSync() / 1024).toStringAsFixed(2)
          : (image!.lengthInBytes / 1024).toStringAsFixed(2);
      final compressedSizeKB =
          (File(compressedPhoto.path).lengthSync() / 1024).toStringAsFixed(2);

      log.d(":::::Original Image Size: $originalSizeKB KB");
      log.d(":::::Compressed Image Size: $compressedSizeKB KB");
      log.d(":::::Compressed File Path: ${compressedPhoto.path}");

      return compressedPhoto;
    } catch (e) {
      log.d("Error during image compression: $e");
      rethrow;
    }
  }

  /// Upload an image to the server.
  Future<Response?> uploadImage({
    required String url,
    required File image,
    Map<String, String>? headers,
  }) async {
    try {
      final FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(image.path),
      });

      final response = await _dio.post(
        url,
        data: formData,
        options: Options(headers: headers),
      );

      return response;
    } catch (e) {
      log.d("Error uploading image: $e");
    }
    return null;
  }

  /// Cache an image for offline use.
  Future<String?> downloadImage({
    required String imageUrl,
    required String fileName,
  }) async {
    try {
      if (_isAppwriteFileId(imageUrl)) {
        return await _downloadFromAppwrite(
          fileId: imageUrl,
          fileName: fileName,
        );
      } else {
        return await downloadPublicImage(
          url: imageUrl,
          fileName: fileName,
        );
      }
    } catch (e) {
      log.e("❌ Error caching image: $e");
      return null;
    }
  }

  bool _isAppwriteFileId(String id) => !id.startsWith("http");

  Future<String?> _downloadFromAppwrite({
    required String fileId,
    required String fileName,
    String? token,
  }) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final filePath = "${directory.path}/$fileName";

      log.d("📥 Downloading Appwrite file: $fileId");

      Uint8List bytes = await _storage.getFileView(
        bucketId: ApiConstants.profileBucketId,
        fileId: fileId,
        token: token,
      );

      final file = File(filePath);
      await file.writeAsBytes(bytes);

      log.d("✅ File saved to: $filePath");
      return filePath;
    } on appwrite.AppwriteException catch (e) {
      log.e("❌ Appwrite download failed: ${e.message} (${e.code})");
      return null;
    } catch (e) {
      log.e("❌ Unexpected Appwrite download error: $e");
      return null;
    }
  }

  Future<String?> downloadPublicImage({
    required String url,
    required String fileName,
  }) async {
    final Dio dio = Dio();
    try {
      final directory = await getApplicationDocumentsDirectory();
      final filePath = "${directory.path}/$fileName";

      final response = await dio.download(
        url,
        filePath,
        options: Options(
          receiveTimeout: const Duration(seconds: 20),
          sendTimeout: const Duration(seconds: 20),
        ),
      );

      if (response.statusCode == 200) {
        log.d("✅ Public image downloaded: $filePath");
        return filePath;
      }
    } catch (e) {
      log.e("❌ Public image download failed: $e");
    }
    return null;
  }

  /// Retrieve an image from the cache.
  Future<File?> getCachedImage(String imageUrl) async {
    try {
      final fileInfo = await _cacheManager.getFileFromCache(imageUrl);
      return fileInfo?.file;
    } catch (e) {
      log.d("Error retrieving cached image: $e");
    }
    return null;
  }

  void cacheImage({
    required String imagePath,
    required String imageName,
  }) {
    _cacheManager.putFile(
      imageName,
      File(imagePath).readAsBytesSync(),
    );
  }
}
