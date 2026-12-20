import 'package:flutter/material.dart';
import '../../../../../core/utils/core_utils_exporter.dart';
import '../../../../../core/widget/core_widget_exporter.dart';
import '../../../../authentication/views/widgets/themed_image_render.dart';

class EmptyEventBox extends StatelessWidget {
  final String? message;
  const EmptyEventBox({
    super.key,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        IconBuilder(
          iconPath: AppImage.eventIcon,
          size: HelperFunctions.isTabletDevice(context) ? 70 : 100,
        ),
        Center(
          child: CustomText(
            text: message ?? "No event found",
            size: HelperFunctions.isTabletDevice(context) ? 15 : 18,
          ),
        ),
      ]),
    );
  }
}
