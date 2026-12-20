import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';

import 'core_utils_exporter.dart';

class DatePickerBox extends HookConsumerWidget {
  final String label;
  final double? radius;
  final Function(DateTime)? onChanged;
  final DateTime? minDate; // ✅ new
  final DateTime? maxDate; // ✅ new

  const DatePickerBox({
    super.key,
    required this.label,
    required this.onChanged,
    this.radius,
    this.minDate,
    this.maxDate,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ValueNotifier<DateTime?> selectedDateTime = useState(null);
    final effectiveFillColor = (context.isDarkMode
        ? context.fieldColor.withValues(alpha: .6)
        : context.whiteColor);

    return Container(
      height: context.isSmallDevice ? 50 : 56,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.small),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius ?? 30),
        color: effectiveFillColor,
        border: Border.all(color: context.borderColor, width: 1.w),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomText(
            text: label,
            size: 16.sp,
            color: context.textGreyColor,
            fontFamily: "Lato",
          ),
          IconBuilder(
            iconPath: AppImage.pickedDate,
            noColor: true,
            onTapped: () {
              buildShowCustomDatePickerDialog(
                context,
                onChanged,
                selectedDateTime,
                minDate: minDate,
                maxDate: maxDate,
              );
            },
          ),
        ],
      ),
    );
  }
}

void buildShowCustomDatePickerDialog(
  BuildContext context,
  Function(DateTime)? onChanged,
  ValueNotifier<DateTime?> selectedDate, {
  DateTime? minDate,
  DateTime? maxDate,
}) {
  showCustomDialog(
    context,
    child: Container(
      width: context.deviceWidth * .8,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.medium,
        vertical: AppSpacing.large,
      ),
      decoration: BoxDecoration(
        color: context.backgroundColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          SelectDateBox(
            minDate: minDate ?? DateTime.now(),
            maxDate: maxDate ?? DateTime(DateTime.now().year + 2),
            onChanged: (DateTime? dateTime) {
              selectedDate.value = dateTime;
            },
          ),
          addVerticalSpacing(AppSpacing.medium),
          SwipeButton(
            width: 200,
            text: "Save",
            onClick: () {
              if (selectedDate.value == null) {
                Get.close(1);
                return;
              }
              onChanged?.call(selectedDate.value!);
              Get.close(1);
            },
          ),
        ],
      ),
    ),
  );
}
