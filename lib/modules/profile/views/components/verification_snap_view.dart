import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';

class VerificationSnapView extends StatelessWidget {
  const VerificationSnapView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HexColor("#272727"),
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: HexColor("#272727"),
      ),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            height: 296,
            width: 378.w,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  width: 1,
                  color: HexColor("#605F5F"),
                )),
          ),
          addVerticalSpacing(AppSpacing.xxLarge),
          CustomText(
            text: "Front photo of ID",
            weight: FontWeight.w700,
            size: 16,
            color: Colors.white,
          ),
          addVerticalSpacing(
            AppSpacing.medium,
          ),
          CustomText(
            text: "Position your document within the frame",
            size: 16,
            color: Colors.white,
          ),
          addVerticalSpacing(
            AppSpacing.xxLarge,
          ),
          Image.asset(
            AppImage.snap,
            height: 65,
            width: 65,
          ),
        ]),
      ),
    );
  }
}
