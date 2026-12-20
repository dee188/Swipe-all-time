import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/model/onboarding/image_model_res.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';
import 'package:swipe/modules/authentication/views/widgets/picture_tip_box.dart';

class ImageSelectionBoxBuilder extends ConsumerWidget {
  final String parentLabel;
  const ImageSelectionBoxBuilder({super.key, required this.parentLabel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fromProfile = parentLabel == "profilePreview";
    final imageState = ref.watch(authViewModelProvider);
    final profileImages = imageState.imageModelResponse?.documents ?? [];

    ref.listen(authViewModelProvider, (previous, next) {
      if (previous?.isCreatingImage == true && next.isCreatingImage == false) {
        ref.read(authViewModelProvider.notifier).fetchImages();
        ref.read(profileNotifierProvider.notifier).clearPickedImages();
      }

      if (previous?.isUpdatingImage == true && next.isUpdatingImage == false) {
        ref.read(authViewModelProvider.notifier).fetchImages();
        ref.read(profileNotifierProvider.notifier).clearPickedImages();
      }

      if (previous?.isDeletingImage == true && next.isDeletingImage == false) {
        ref.read(authViewModelProvider.notifier).fetchImages();
      }
    });

    // Always normalize to 6 slots
    final images = [
      ...profileImages,
      ...List.filled((6 - profileImages.length).clamp(0, 6), null)
    ];

    final isUploading = imageState.isFetchingImage;

    return Column(
      children: [
        GridView.builder(
          itemCount: 6,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: HelperFunctions.isTabletDevice(context) ? 6 : 3,
            mainAxisSpacing: 30,
            crossAxisSpacing: 15,
          ),
          itemBuilder: (ctx, index) {
            final doc = images[index];
            return ImageUploadItemBox(
              label: "${parentLabel}_$index",
              imageUrl: doc?.fileUrl,
              onDelete: doc != null
                  ? () => _deleteImage(
                        context,
                        ref,
                        doc,
                        index,
                        images,
                      )
                  : null,
              onEdit: doc != null
                  ? () => _editImage(
                        context,
                        ref,
                        doc,
                        index,
                      )
                  : null,
              isUploading: isUploading,
            );
          },
        ),
        addVerticalSpacing(AppSpacing.large),
        if (!fromProfile) const PictureUploadTipSheetBox(),
      ],
    );
  }

  void _deleteImage(
    BuildContext context,
    WidgetRef ref,
    ImageDocuments doc,
    int index,
    List<ImageDocuments?> images,
  ) {
    final activeImagesCount = images.whereType<ImageDocuments>().length;
    if (index == 0 && activeImagesCount == 1) {
      ToastNotification.showSimpleNotification(
        title: "You must have at least ONE image.",
      );
      return;
    }
    ref.read(authViewModelProvider.notifier).deleteImage(
          context,
          docId: doc.id ?? '',
        );
  }

  Future<void> _editImage(
    BuildContext context,
    WidgetRef ref,
    ImageDocuments doc,
    int index,
  ) async {
    await ref.read(profileNotifierProvider.notifier).pickImage(
          context: context,
          label: "${parentLabel}_$index",
          imageUrl: doc.fileUrl,
          isProfileImage: false,
          isUpdate: true,
        );
  }
}

class ImageUploadItemBox extends ConsumerWidget {
  final String label;
  final String? imageUrl;
  final bool isUploading;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const ImageUploadItemBox({
    super.key,
    required this.label,
    this.imageUrl,
    this.onDelete,
    this.onEdit,
    this.isUploading = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageFile = ref.watch(profileNotifierProvider).images?[label];

    return GestureDetector(
      onTap: () => ref.read(profileNotifierProvider.notifier).pickImage(
            context: context,
            label: label,
            imageUrl: imageUrl,
            isUpdate: false,
          ),
      child: Stack(
        children: [
          _buildImageContainer(context, imageFile),
          if (imageFile != null || imageUrl != null) ...[
            if (onEdit != null) _buildEditIcon(onEdit!),
            if (onDelete != null) _buildDeleteIcon(onDelete!)
          ],
        ],
      ),
    );
  }

  Widget _buildImageContainer(BuildContext context, XFile? imageFile) {
    return Skeletonizer(
      enabled: isUploading,
      child: Container(
        height: 1.sh * .2,
        width: 1.sw * .3,
        decoration: BoxDecoration(
          color: context.pictureBoxColor,
          borderRadius: BorderRadius.circular(6.r),
          border: Border.all(
            color: HexColor("#b9b9b9"),
            width: 1.w,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6.r),
          child: imageFile != null
              ? Image.file(
                  File(imageFile.path),
                  fit: BoxFit.cover,
                )
              : imageUrl != null
                  ? SwipeImageWidget(
                      imageUrl: imageUrl,
                      allowFullScreen: true,
                    )
                  : SizedBox(
                      height: 20.h,
                      child: Center(
                        child: SvgPicture.asset(
                          AppImage.imagePlaceHolder,
                          height: 20.h,
                        ),
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildEditIcon(VoidCallback onEdit) => Positioned(
        top: 40.h,
        right: 5.w,
        child: _circleIcon(AppImage.editIcon, onEdit),
      );

  Widget _buildDeleteIcon(VoidCallback onDelete) => Positioned(
        top: 5.h,
        right: 5.w,
        child: _circleIcon(AppImage.trashIcon, onDelete),
      );

  Widget _circleIcon(String asset, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: CircleAvatar(
          radius: 15.r,
          child: SvgPicture.asset(
            asset,
            colorFilter: ColorFilter.mode(
              HexColor('#D92D20'),
              BlendMode.srcIn,
            ),
            height: 18.h,
          ),
        ),
      );
}
