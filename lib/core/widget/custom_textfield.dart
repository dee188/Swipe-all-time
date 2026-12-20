import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';

import 'spacer.dart';

class CustomLabelTextField extends HookWidget {
  final String hintText;
  final String? labelText;
  final String? labelFontFamily;
  final bool isPassword;
  final bool isRequired;
  final bool isNumber;
  final bool isReadOnly;
  final bool noBorder;
  final bool noMaxLine;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Widget? customLabel;
  final double? radius;
  final double? labelSize;
  final double? boxHPadding;
  final int? minLines;
  final int? maxLines;
  final EdgeInsetsGeometry? padding;
  final Color? hintColor;
  final Color? fillColor;
  final FontWeight? labelWeight;
  final FontWeight? hintWeight;
  final TextEditingController? textCtrl;
  final Function(String?)? onChange;
  final List<TextInputFormatter>? textInputForm;

  const CustomLabelTextField({
    super.key,
    required this.hintText,
    this.hintColor,
    this.fillColor,
    this.boxHPadding,
    this.noMaxLine = false,
    this.labelFontFamily,
    this.labelWeight,
    this.labelText,
    this.customLabel,
    this.textInputForm,
    this.radius,
    this.labelSize,
    this.minLines,
    this.maxLines,
    this.padding,
    this.isPassword = false,
    this.isRequired = false,
    this.isNumber = false,
    this.isReadOnly = false,
    this.noBorder = false,
    this.textCtrl,
    this.onChange,
    this.prefixIcon,
    this.suffixIcon,
    this.hintWeight,
  });

  @override
  Widget build(BuildContext context) {
    final showPassword = useState(!isPassword);

    final effectiveFillColor = fillColor ??
        (context.isDarkMode
            ? context.fieldColor.withValues(alpha: .6)
            : context.whiteColor);

    // ✅ Intelligent capitalization:
    // Passwords & numbers -> none
    // All other fields -> sentences
    final textCap = (isPassword || isNumber)
        ? TextCapitalization.none
        : TextCapitalization.sentences;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ✅ Label
        if (labelText != null && labelText!.isNotEmpty) ...[
          Text.rich(
            TextSpan(
              text: labelText!,
              style: TextStyle(
                color: context.labelTextColor,
                fontWeight: labelWeight,
                fontSize: labelSize ?? 14.sp,
                fontFamily: labelFontFamily ?? "Lato",
              ),
              children: isRequired
                  ? [
                      TextSpan(
                        text: ' *',
                        style: GoogleFonts.lato(
                          fontSize: 15.sp,
                          color: ThemeColors.redColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ]
                  : const [],
            ),
          ),
          addVerticalSpacing(5),
        ],

        // ✅ Main input box — keyboard-safe, no double padding
        LayoutBuilder(
          builder: (context, constraints) {
            final keyboardVisible =
                MediaQuery.of(context).viewInsets.bottom > 0;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              constraints: BoxConstraints(
                minHeight: 48.h,
                maxHeight: noMaxLine ? double.infinity : 180.h,
              ),
              padding: padding ??
                  EdgeInsets.symmetric(
                    horizontal: boxHPadding ?? AppSpacing.medium,
                    vertical: keyboardVisible ? 2.h : 0,
                  ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius ?? 30.r),
                color: effectiveFillColor,
                border: noBorder
                    ? null
                    : Border.all(
                        color: fillColor ?? context.borderColor,
                        width: 1.w,
                      ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (prefixIcon != null) prefixIcon!.paddingOnly(right: 8.w),

                  // ✅ Text Field
                  Expanded(
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        textSelectionTheme: TextSelectionThemeData(
                          cursorColor: context.primaryColor,
                          selectionColor:
                              context.primaryColor.withValues(alpha: 0.25),
                          selectionHandleColor: context.primaryColor,
                        ),
                      ),
                      child: TextFormField(
                        controller: textCtrl,
                        obscureText: !showPassword.value,
                        readOnly: isReadOnly,
                        minLines: minLines ?? 1,
                        maxLines: noMaxLine ? null : maxLines ?? 1,
                        keyboardType: isNumber
                            ? TextInputType.number
                            : TextInputType.text,
                        textInputAction: Platform.isIOS
                            ? TextInputAction.done
                            : TextInputAction.next,
                        cursorColor: context.blackColor,
                        inputFormatters: textInputForm,
                        textCapitalization: textCap,
                        style: GoogleFonts.lato(
                          color: context.blackColor,
                          fontSize: 16.sp,
                          height: 1.3,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: true,
                          fillColor: effectiveFillColor,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: keyboardVisible ? 6.h : 10.h,
                          ),
                          hintText: hintText,
                          hintStyle: GoogleFonts.lato(
                            fontSize: 15.sp,
                            color: hintColor ??
                                context.textGreyColor.withValues(alpha: .8),
                            fontWeight: hintWeight,
                          ),
                        ),
                        onChanged: onChange,
                      ),
                    ),
                  ),

                  // ✅ Password toggle or custom suffix
                  if (isPassword && suffixIcon == null)
                    GestureDetector(
                      onTap: () => showPassword.value = !showPassword.value,
                      child: Icon(
                        showPassword.value
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: HelperFunctions.isTabletDevice(context)
                            ? 26.sp
                            : 24.sp,
                        color: context.textGreyColor,
                      ).paddingOnly(left: 8.sp),
                    ),
                  if (suffixIcon != null) suffixIcon!.paddingOnly(left: 8.w),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
