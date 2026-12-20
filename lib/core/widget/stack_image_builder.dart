import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';

import 'core_widget_exporter.dart';
import 'spacer.dart';

class StackImageBuilder extends StatelessWidget {
  final List<String> imageList;

  final double? imageRadius, textSize;

  final int? imageCount;

  final int totalCount;
  final String? extraText;
  final double? imageBorderWidth;
  final Color? imageBorderColor, textColor;
  final Color? extraCountBorderColor;

  final Color backgroundColor;
  final StackImageSource? imageSource;

  final bool showTotalCount;
  const StackImageBuilder({
    super.key,
    required this.imageList,
    this.imageRadius = 25,
    this.imageCount = 3,
    this.extraText,
    this.textSize,
    this.textColor,
    required this.totalCount,
    this.imageBorderWidth = 2,
    this.imageBorderColor = Colors.grey,
    this.imageSource = StackImageSource.network,
    this.showTotalCount = true,
    this.extraCountBorderColor,
    this.backgroundColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    var items = List.from(imageList);
    int size =
        imageCount != null ? imageCount!.clamp(0, items.length) : items.length;
    int endIndex = (size - 1).clamp(0, items.length);

    var widgetList = items.isNotEmpty
        ? items
            .sublist(0, endIndex)
            .asMap()
            .map(
              (index, value) => MapEntry(
                index,
                Padding(
                  padding: EdgeInsets.only(left: 0.4 * imageRadius! * index),
                  child: circularItem(value),
                ),
              ),
            )
            .values
            .toList()
        : [
            SizedBox.shrink(),
          ];
    return Row(
      children: <Widget>[
        widgetList.isNotEmpty
            ? Stack(
                clipBehavior: Clip.none,
                children: widgetList,
              )
            : SizedBox(),
        if (showTotalCount && totalCount - widgetList.length > 0) ...[
          addHorizontalSpacing(AppSpacing.small),
          CustomText(
            text: "+${totalCount - widgetList.length} more ${extraText ?? ""}",
            size: textSize ?? 10,
            fontFamily: "Lato",
            color: textColor ?? HexColor("#A786BE"),
          ),
        ],
      ],
    );
  }

  Widget circularItem(dynamic item) {
    return circularImage(item);
  }

  Widget circularImage(String imageUrl) {
    return Container(
      height: (imageRadius ?? 0) + 2,
      width: (imageRadius ?? 0) + 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor,
        border: Border.all(
          color: imageBorderColor!,
          width: imageBorderWidth!,
        ),
      ),
      child: (imageSource != StackImageSource.network)
          ? Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: imageProvider(imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: imageProvider(imageUrl),
            ),
    );
  }

  dynamic imageProvider(dynamic imageUrl) {
    if (imageSource == StackImageSource.asset) {
      return AssetImage(imageUrl);
    } else if (imageSource == StackImageSource.file) {
      return FileImage(imageUrl);
    }
    return SwipeImageWidget(
      imageUrl: imageUrl,
      usePlaceholder: (imageUrl == null || imageUrl == '') ? true : false,
      height: imageRadius ?? 30.r,
      width: imageRadius ?? 30.r,
    );
  }
}

enum StackImageSource { asset, network, file }
