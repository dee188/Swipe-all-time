import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';

import 'custom_text.dart';
import 'spacer.dart';

class CustomLabelDropDown extends HookWidget {
  final String hintText;
  final String? selectedText;
  final String? labelText;
  final List<String> items;
  final bool isDropFullWidth;
  final FontWeight? labelWeight;
  final bool isRequired, isReadOnly;
  final Widget? customLabel;
  final double? radius;
  final Color? hintColor;
  final Function(String?)? onChange;
  final Widget? customChild;

  const CustomLabelDropDown({
    super.key,
    required this.hintText,
    this.hintColor,
    required this.items,
    this.labelText,
    this.labelWeight,
    this.selectedText,
    this.radius,
    this.customLabel,
    this.isRequired = false,
    this.isDropFullWidth = true,
    this.isReadOnly = false,
    this.onChange,
    this.customChild,
  });

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<bool> showPassword = useState(false);
    List<String> redTexts = ["Unmatch", "Report"];

    final effectiveFillColor = (context.isDarkMode
        ? context.fieldColor.withValues(alpha: .6)
        : context.whiteColor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null && labelText!.isNotEmpty) ...[
          CustomText(
            text: labelText!,
            color: context.labelTextColor,
            weight: labelWeight,
          ),
          addVerticalSpacing(5),
        ],
        PopupMenuButton(
          elevation: 4,
          splashRadius: 0,
          enabled: !isReadOnly,
          constraints: isDropFullWidth
              ? BoxConstraints(
                  maxHeight: context.deviceHeight * .45,
                  minWidth: context.deviceWidth - 100,
                  maxWidth:
                      context.deviceWidth - Constants.pageHorizontalPadding,
                )
              : null,
          position: PopupMenuPosition.under,
          color: context.backgroundColor,
          shadowColor: context.borderColor.withValues(
            alpha: 0.3,
          ),
          padding: EdgeInsets.zero,
          onOpened: () {
            showPassword.value = true;
          },
          onCanceled: () {
            showPassword.value = false;
          },
          onSelected: (val) {
            showPassword.value = false;
          },
          itemBuilder: (context) {
            return items.map((item) {
              return PopupMenuItem<String>(
                value: item,
                onTap: () {
                  onChange?.call(item);
                },
                child: SizedBox(
                  width: isDropFullWidth ? context.deviceWidth : null,
                  child: CustomText(
                    text: item,
                    size: HelperFunctions.isTabletDevice(context) ? 10 : 16,
                    color: redTexts.contains(item)
                        ? HexColor("#FF3B30")
                        : context.isDarkMode
                            ? context.blackColor.withValues(alpha: .9)
                            : context.textGreyColor,
                  ),
                ),
              );
            }).toList();
          },
          child: customChild ??
              Container(
                height: 50.h,
                padding: EdgeInsets.only(
                  left: 15.w,
                  right: 5.w,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius ?? 26.r),
                  color: effectiveFillColor,
                  border: Border.all(color: context.borderColor, width: 1.w),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      text: selectedText ?? hintText,
                      size: HelperFunctions.isTabletDevice(context) ? 10 : 14,
                      color: selectedText != null
                          ? context.blackColor
                          : context.textGreyColor,
                      weight: selectedText != null
                          ? FontWeight.w500
                          : FontWeight.w400,
                    ),
                    SvgPicture.asset(
                      AppImage.dropDown,
                      height: 40.h,
                      width: 40.w,
                    ),
                  ],
                ),
              ),
        ),
      ],
    );
  }
}
