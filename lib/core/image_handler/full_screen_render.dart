import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';

import 'swipe_image_render.dart';

class ImageFullScreenView extends StatelessWidget {
  const ImageFullScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final String imageUrl = Get.arguments as String;
    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: Stack(children: [
        SwipeImageWidget(
          imageUrl: imageUrl,
          height: context.deviceHeight,
          width: context.deviceWidth,
        ),
        Positioned(
          top: 60,
          right: 20,
          child: GestureDetector(
            onTap: () {
              Get.back();
            },
            child: CircleAvatar(
              radius: 25,
              backgroundColor: context.blackColor.withValues(
                alpha: 0.5,
              ),
              child: Icon(
                Icons.close,
                color: Colors.white,
              ),
            ),
          ),
        )
      ]),
    );
  }
}
