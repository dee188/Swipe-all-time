import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:wechat_camera_picker/wechat_camera_picker.dart';

import '../../../../../core/image_handler/swipe_image_render.dart';
import '../../../../../core/utils/core_utils_exporter.dart';
import '../../../../../core/widget/core_widget_exporter.dart';
import '../../../../../core/widget/spacer.dart';
import '../../../data/model/media_entity.dart';
import '../data/status_provider.dart';
import '../../../data/view_model/media_controller.dart';

class MediaGrid extends HookConsumerWidget {
  const MediaGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedFileType = ref.watch(activeStatusFileType);
    useEffect(() {
      WidgetsFlutterBinding.ensureInitialized().addPostFrameCallback((_) {
        ref
            .read(
              mediaControllerProvider.notifier,
            )
            .loadMedia(selectedFileType);
      });

      return null;
    }, [selectedFileType]);
    final mediaState = ref.watch(mediaControllerProvider);
    final MediaModel? mediaInfo = mediaState.assetBox?.firstWhereOrNull(
      (media) => media?.type == selectedFileType.name,
    );
    final isLoading = mediaState.isLoading ?? false;
    log.d(":::There are response ::: 00");
    log.d(":::There are response ::: 00 : ${mediaInfo?.assets.length}");
    if (isLoading) {
      return Center(
        child: RotatingImageLoader(
          imagePath: AppImage.loader,
          size: 80,
        ),
      );
    }
    if (mediaInfo?.assets.isEmpty ?? true) {
      return Center(
        child: CustomText(
          text: "No media found",
          color: Colors.white,
        ),
      );
    }

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: mediaInfo?.assets.length,
      padding: EdgeInsets.symmetric(
        vertical: AppSpacing.medium,
      ),
      itemBuilder: (context, index) {
        final AssetEntity media = mediaInfo!.assets[index];
        return GestureDetector(
          onTap: () async {
            File? file = await media.file;
            if (context.mounted) {
              ref
                  .read(
                    statusProvider.notifier,
                  )
                  .processSelectedImage(context, file: file);
            }
          },
          child: SwipeImageWidget(
            imageUrl: media,
            fit: BoxFit.cover,
            fileType: ImageType.entity,
            height: 300,
            width: 300,
          ),
        );
      },
    );
  }
}
