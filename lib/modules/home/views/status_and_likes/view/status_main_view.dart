import 'package:flutter/material.dart';
import '../../../../../core/utils/core_utils_exporter.dart';
import '../../../../../core/widget/spacer.dart';
import '../widget/media_grid.dart';
import '../widget/status_widget_exporter.dart';

class StatusMainView extends StatelessWidget {
  const StatusMainView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: Column(children: [
          addVerticalSpacing(AppSpacing.medium),
          StatusCreateTopBox(),
          Expanded(
            child: MediaGrid(),
          ),
        ]),
      ),
    );
  }
}
