import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';

import 'custom_text.dart';

class SwipeButton extends StatelessWidget {
  final double width;
  final double? height;
  final String text;
  final String? textFamily;
  final double? textSize;
  final FontWeight? textFontWeight;
  final Color? color;
  final Color? textColor;
  final Color? fillColor;
  final Color? loaderColor;
  final Widget? child;
  final bool outline;
  final bool? loading;
  final bool isClickable;
  final double? radius, borderWidth;
  final VoidCallback? onClick;

  const SwipeButton({
    super.key,
    required this.width,
    required this.text,
    this.onClick,
    this.height,
    this.color,
    this.textFamily,
    this.fillColor,
    this.textFontWeight,
    this.outline = false,
    this.textColor,
    this.loaderColor,
    this.borderWidth,
    this.loading = false,
    this.child,
    this.radius,
    this.textSize,
    this.isClickable = true,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = !isClickable || onClick == null;

    final Color resolvedTextColor = isDisabled
        ? context.whiteColor.withValues(alpha: 0.6)
        : textColor ??
            (outline ? context.primaryColor : context.textWhiteColor);

    final Color resolvedButtonColor = loading == true
        ? context.buttonInactiveColor.withValues(alpha: 0.5)
        : isDisabled
            ? context.buttonInactiveColor.withValues(alpha: 0.5)
            : outline
                ? fillColor ?? Colors.transparent
                : color ?? context.buttonColor;

    Widget loader = SizedBox(
      width: 18.w,
      height: 18.h,
      child: CircularProgressIndicator(
        strokeWidth: 2.w,
        valueColor: AlwaysStoppedAnimation<Color>(
          loaderColor ?? Colors.white,
        ),
      ),
    );

    Widget content;
    if (child != null) {
      content = child!;
    } else if (loading == true) {
      content = loader;
    } else {
      content = CustomText(
        fontFamily: textFamily ?? "Lato",
        text: text,
        size: HelperFunctions.isTabletDevice(context)
            ? 12.sp
            : textSize ?? (context.isSmallDevice ? 13.sp : 16.sp),
        isCenter: true,
        weight: textFontWeight ?? (outline ? FontWeight.w700 : FontWeight.w600),
        color: resolvedTextColor,
      );
    }

    return GestureDetector(
      onTap: isDisabled || loading == true ? null : onClick,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        constraints: BoxConstraints(minWidth: width),
        height: height ??
            (context.isTablet
                ? 50.h
                : context.isSmallDevice
                    ? 45.h
                    : 50.h),
        padding: EdgeInsets.symmetric(horizontal: 5.w),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: resolvedButtonColor,
          borderRadius: BorderRadius.circular(radius ?? 60),
          border: Border.all(
            color: outline
                ? (color ??
                    (isDisabled
                        ? context.borderColor.withValues(alpha: 0.4)
                        : context.primaryColor))
                : Colors.transparent,
            width: outline ? (borderWidth ?? 1.2.w) : 0.w,
          ),
        ),
        child: content,
      ),
    );
  }
}

class BorderButton extends StatelessWidget {
  final String label;
  final Color? borderColor;
  final Color? textColor;
  final Color? svgColor;
  final bool loading;
  final VoidCallback? onTapped;

  const BorderButton({
    super.key,
    required this.label,
    this.onTapped,
    this.borderColor,
    this.textColor,
    this.svgColor,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SwipeButton(
      width: 100,
      text: label,
      outline: true,
      color: borderColor ?? context.textWhiteColor,
      loaderColor: textColor ?? context.primaryColor,
      loading: loading,
      onClick: loading ? null : onTapped,
      child: loading
          ? SizedBox(
              width: 18.w,
              height: 18.h,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  textColor ?? context.primaryColor,
                ),
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomText(
                  text: label,
                  color: textColor ?? context.textWhiteColor,
                  size: HelperFunctions.isTabletDevice(context)
                      ? 11.sp
                      : Constants.buttonTextSize,
                  weight: FontWeight.w600,
                ),
              ],
            ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:swipe/config/theme/app_theme.dart';
// import 'package:swipe/core/utils/core_utils_exporter.dart';

// import 'custom_text.dart';

// class SwipeButton extends StatelessWidget {
//   final double width;
//   final double? height;
//   final String text;
//   final String? textFamily;
//   final double? textSize;
//   final FontWeight? textFontWeight;
//   final Color? color;
//   final Color? textColor;
//   final Color? fillColor;
//   final Color? loaderColor;
//   final Widget? child;
//   final bool outline;
//   final bool? loading;
//   final double? radius, borderWidth;
//   final VoidCallback? onClick;

//   const SwipeButton({
//     super.key,
//     required this.width,
//     required this.text,
//     this.onClick,
//     this.height,
//     this.color,
//     this.textFamily,
//     this.fillColor,
//     this.textFontWeight,
//     this.outline = false,
//     this.textColor,
//     this.loaderColor,
//     this.borderWidth,
//     this.loading = false,
//     this.child,
//     this.radius,
//     this.textSize,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final bool isDisabled = onClick == null;

//     final Color resolvedTextColor = isDisabled
//         ? context.whiteColor
//         : textColor ??
//             (outline ? context.primaryColor : context.textWhiteColor);

//     final Color resolvedButtonColor = isDisabled
//         ? context.buttonInactiveColor
//         : outline
//             ? fillColor ?? Colors.transparent
//             : color ?? context.buttonColor;

//     Widget loader = SizedBox(
//       width: 18.w,
//       height: 18.h,
//       child: CircularProgressIndicator(
//         strokeWidth: 2.w,
//         valueColor: AlwaysStoppedAnimation<Color>(loaderColor ?? Colors.white),
//       ),
//     );

//     Widget content;
//     if (child != null) {
//       content = child!;
//     } else if (loading == true) {
//       content = loader;
//     } else {
//       content = CustomText(
//         fontFamily: textFamily ?? "Lato",
//         text: text,
//         size: HelperFunctions.isTabletDevice(context)
//             ? 12.sp
//             : textSize ?? (context.isSmallDevice ? 13.sp : 16.sp),
//         isCenter: true,
//         weight: textFontWeight ?? (outline ? FontWeight.w700 : FontWeight.w600),
//         color: resolvedTextColor,
//       );
//     }

//     return GestureDetector(
//       onTap: isDisabled || loading == true ? null : onClick,
//       child: Container(
//         constraints: BoxConstraints(minWidth: width),
//         height: height ??
//             (context.isTablet
//                 ? 50.h
//                 : context.isSmallDevice
//                     ? 45.h
//                     : 50.h),
//         padding: EdgeInsets.symmetric(horizontal: 5.w),
//         alignment: Alignment.center,
//         decoration: BoxDecoration(
//           color: resolvedButtonColor,
//           borderRadius: BorderRadius.circular(radius ?? 60),
//           border: Border.all(
//             color:
//                 outline ? (color ?? context.primaryColor) : Colors.transparent,
//             width: outline ? (borderWidth ?? 1.2.w) : 0.w,
//           ),
//         ),
//         child: content,
//       ),
//     );
//   }
// }

// class BorderButton extends StatelessWidget {
//   final String label;
//   final Color? borderColor;
//   final Color? textColor;
//   final Color? svgColor;
//   final bool loading;
//   final VoidCallback? onTapped;

//   const BorderButton({
//     super.key,
//     required this.label,
//     this.onTapped,
//     this.borderColor,
//     this.textColor,
//     this.svgColor,
//     this.loading = false,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return SwipeButton(
//       width: 100,
//       text: label,
//       outline: true,
//       color: borderColor ?? context.textWhiteColor,
//       loaderColor: textColor ?? context.primaryColor,
//       loading: loading,
//       onClick: loading ? null : onTapped,
//       child: loading
//           ? SizedBox(
//               width: 18.w,
//               height: 18.h,
//               child: CircularProgressIndicator(
//                 strokeWidth: 2,
//                 valueColor: AlwaysStoppedAnimation<Color>(
//                   textColor ?? context.primaryColor,
//                 ),
//               ),
//             )
//           : Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 CustomText(
//                   text: label,
//                   color: textColor ?? context.textWhiteColor,
//                   size: HelperFunctions.isTabletDevice(context)
//                       ? 11.sp
//                       : Constants.buttonTextSize,
//                   weight: FontWeight.w600,
//                 ),
//               ],
//             ),
//     );
//   }
// }
