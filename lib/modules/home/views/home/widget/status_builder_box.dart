import 'package:flutter/material.dart';
import '../../../../../core/utils/core_utils_exporter.dart';
import '../../../../../core/widget/spacer.dart';
import 'status_item_box.dart';

class StatusBuilderBox extends StatelessWidget {
  const StatusBuilderBox({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: context.isSmallDevice ? 85 : 105,
      width: context.deviceWidth,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        shrinkWrap: true,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        itemBuilder: (cxt, index) {
          return StatusItemBox();
        },
        separatorBuilder: (_, __) {
          return addHorizontalSpacing(20);
        },
        itemCount: 10,
      ),
    );
  }
}
