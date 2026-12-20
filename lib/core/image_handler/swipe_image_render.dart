import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/rotating_image_loader.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';

import 'image_service.dart';

enum ImageType { network, entity }

class SwipeImageWidget extends ConsumerWidget {
  final dynamic imageUrl;
  final double width;
  final double? height;
  final int quality;
  final bool usePlaceholder;
  final bool allowFullScreen;
  final ImageType fileType;
  final BoxFit fit;

  const SwipeImageWidget({
    required this.imageUrl,
    this.usePlaceholder = false,
    this.width = 500,
    this.height = 300,
    this.quality = 75,
    this.allowFullScreen = false,
    this.fit = BoxFit.cover,
    this.fileType = ImageType.network,
    super.key,
  });

  // Constructor for natural height
  const SwipeImageWidget.naturalHeight({
    required this.imageUrl,
    this.usePlaceholder = false,
    this.width = 500,
    this.quality = 75,
    this.allowFullScreen = false,
    this.fit = BoxFit.fitWidth,
    this.fileType = ImageType.network,
    super.key,
  }) : height = null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // We use different providers based on the file type
    final AsyncValue<File?> cachedImage = fileType == ImageType.network
        ? ref.watch(cachedNetworkImageProvider(imageUrl))
        : ref.watch(cachedEntityImageProvider(imageUrl));

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      switchInCurve: Curves.easeIn,
      switchOutCurve: Curves.easeOut,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
      child: _buildChild(context, cachedImage),
    );
  }

  Widget _buildChild(BuildContext context, AsyncValue<File?> snapshot) {
    // If the image URL is already a network URL, load it directly.
    if (imageUrl is String &&
        (imageUrl.startsWith("http://") || imageUrl.startsWith("https://"))) {
      return GestureDetector(
        onTap: allowFullScreen
            ? () => Get.toNamed(Routes.imageFullScreen, arguments: imageUrl)
            : null,
        child: Image.network(
          imageUrl,
          key: ValueKey(imageUrl),
          fit: fit,
          width: width,
          height: height,
          errorBuilder: (context, error, stackTrace) {
            return _errorPlaceholder();
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return _loadingPlaceholder();
          },
        ),
      );
    }

    // Otherwise, use the cached image logic
    if (snapshot.isLoading) {
      return _loadingPlaceholder();
    }

    final file = snapshot.asData?.value;
    if (snapshot.hasError || file == null) {
      return _errorPlaceholder();
    }

    return GestureDetector(
      onTap: allowFullScreen
          ? () => Get.toNamed(Routes.imageFullScreen, arguments: imageUrl)
          : null,
      child: _buildImage(file),
    );
  }

  Widget _loadingPlaceholder() {
    return SizedBox(
      height: height ?? 200,
      width: width,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RotatingImageLoader(
            imagePath: AppImage.loader,
            size: (height ?? 100) > 40 ? 40 : (height ?? 200),
          ),
        ],
      ),
    );
  }

  Widget _errorPlaceholder() {
    return usePlaceholder
        ? IconBuilder(iconPath: AppImage.appIconTwo, size: height ?? 200)
        : SizedBox(
            height: height ?? 200,
            width: width,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error,
                    size: 48.sp,
                    color: Colors.red,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Failed to load image.',
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          );
  }

  Widget _buildImage(File file) {
    return Image.file(
      file,
      key: ValueKey(file.path),
      fit: fit,
      width: width,
      height: height,
    );
  }
}

// Provider for network images
final cachedNetworkImageProvider = FutureProvider.family<File?, String>(
  (ref, imageUrl) async {
    if (imageUrl.isEmpty || Uri.tryParse(imageUrl)?.isAbsolute != true) {
      log.e("❌ Invalid URL: $imageUrl");
      return null;
    }

    final imageService = ref.read(localImageServiceProvider);
    final cachedFileName = HelperFunctions.getCompressedFileName(imageUrl);

    // 🔹 Check cache
    final cacheFile = await imageService.getCachedImage(cachedFileName);
    if (cacheFile != null) return cacheFile;

    // 🔹 Download
    final result = await imageService.downloadImage(
      fileName: cachedFileName,
      imageUrl: imageUrl,
    );
    if (result == null) {
      log.e("❌ Failed to download image for URL: $imageUrl");
      return null;
    }

    // 🔹 Compress
    final compressedFile = await imageService.compressImage(
      imagePath: result,
      isPath: true,
      fileName: cachedFileName,
      outputFormat: "webp",
    );

    // 🔹 Cache
    imageService.cacheImage(
      imagePath: compressedFile.path,
      imageName: cachedFileName,
    );

    return File(compressedFile.path);
  },
);

// Provider for entity images
final cachedEntityImageProvider = FutureProvider.family<File?, dynamic>(
  (ref, entity) async {
    try {
      final imageService = ref.read(localImageServiceProvider);
      final file = await entity.file;

      log.d("::::This is the file path::: ${file.path}");

      final cachedFileName = HelperFunctions.getCompressedFileName(file.path);

      // 🔹 Check cache
      final cacheFile = await imageService.getCachedImage(cachedFileName);
      if (cacheFile != null) return cacheFile;

      // 🔹 Compress
      final compressedFile = await imageService.compressImage(
        imagePath: file.path,
        isPath: true,
        fileName: cachedFileName,
        outputFormat: "webp",
      );

      // 🔹 Cache
      imageService.cacheImage(
        imagePath: compressedFile.path,
        imageName: cachedFileName,
      );

      return File(compressedFile.path);
    } catch (e) {
      log.d('❌ Error processing entity image: $e');
      return null;
    }
  },
);

class HttpImageRenderer extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final bool allowFullScreen;
  final bool usePlaceholder;

  const HttpImageRenderer({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.allowFullScreen = false,
    this.usePlaceholder = false,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty || imageUrl.contains("undefined")) {
      return _errorPlaceholder();
    }

    return GestureDetector(
      onTap: allowFullScreen
          ? () => Get.toNamed(Routes.imageFullScreen, arguments: imageUrl)
          : null,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, url) => _loadingPlaceholder(),
        errorWidget: (context, url, error) => _errorPlaceholder(),
      ),
    );
  }

  Widget _loadingPlaceholder() {
    if (usePlaceholder) {
      return SizedBox(
        width: width,
        height: height,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    return SizedBox(
      width: width,
      height: height,
      child: const Center(child: Icon(Icons.image, color: Colors.grey)),
    );
  }

  Widget _errorPlaceholder() {
    return usePlaceholder
        ? IconBuilder(iconPath: AppImage.appIconTwo, size: height ?? 200)
        : SizedBox(
            height: height ?? 200,
            width: width,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error,
                    size: 48.sp,
                    color: Colors.red,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Failed to load image.',
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          );
  }
}
