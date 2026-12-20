import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';

class SwipeBorderBackButton extends StatelessWidget {
  const SwipeBorderBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: () => Get.back(),
        child: Container(
          height: context.isSmallDevice ? 35 : 44,
          width: context.isSmallDevice ? 35 : 44,
          padding: EdgeInsets.only(left: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                width: 1,
                color: HexColor("#E3E7EA"),
              )),
          child: Icon(
            Icons.arrow_back_ios,
            color: HexColor("#E3E7EA"),
            size: 24.sp,
          ),
        ),
      ),
    );
  }
}
