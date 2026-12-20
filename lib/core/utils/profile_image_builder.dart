import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/cores/others/logger_service.dart';

import 'core_utils_exporter.dart';

class ProfileImageBuilder extends HookConsumerWidget {
  final double? radius;
  final String imageUrl;
  const ProfileImageBuilder({
    super.key,
    this.radius = 25,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ValueNotifier<String?> userImage = useState(null);
    useEffect(
      () {
        log.d(":::::current Image Url::: $imageUrl");
        if (!imageUrl.startsWith("https")) {
          userImage.value = HelperFunctions.getFileUrl(
            fileId: imageUrl,
            bucketId: ApiConstants.profileBucketId,
          );
        } else if (imageUrl.isNotEmpty) {
          userImage.value = imageUrl;
        }
        return null;
      },
      [imageUrl],
    );
    if (imageUrl.isEmpty || userImage.value == null) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: AssetImage(
          "assets/images/app_icon2.png",
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: SwipeImageWidget(
        imageUrl: userImage.value!,
        allowFullScreen: true,
        usePlaceholder: true,
        height: radius! * 2,
        width: radius! * 2,
      ),
    );
  }
}
