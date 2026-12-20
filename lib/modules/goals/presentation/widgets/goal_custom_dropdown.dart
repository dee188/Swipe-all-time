import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/widget/custom_text.dart';

typedef LabelBuilder<T> = String Function(T value);

/// Plain dropdown field (no label). Opens a modal bottom sheet to pick.
class NewCustomDropDown<T> extends StatelessWidget {
  final List<T> items;
  final T? value;
  final Color? fillColor;
  final ValueChanged<T?>? onChanged;
  final LabelBuilder<T> labelBuilder;

  final String? hintText;
  final bool enabled;
  final double radius;
  final EdgeInsetsGeometry contentPadding;
  final Widget? leading;
  final String? bottomSheetTitle;

  const NewCustomDropDown({
    super.key,
    required this.items,
    required this.labelBuilder,
    this.value,
    this.fillColor,
    this.onChanged,
    this.hintText,
    this.enabled = true,
    this.radius = 10,
    this.contentPadding = const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 14,
    ),
    this.leading,
    this.bottomSheetTitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = context.blackColor;
    final hintColor = textColor.withValues(alpha: .5);

    final selectedText = (value != null) ? labelBuilder(value as T) : null;
    final effectiveFillColor = context.isDarkMode
        ? context.fieldColor.withValues(alpha: .6)
        : context.whiteColor;

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: enabled ? () => _openSheet(context) : null,
        child: Container(
          decoration: BoxDecoration(
            color: fillColor ?? effectiveFillColor,
            borderRadius: BorderRadius.circular(radius),
          ),
          padding: contentPadding,
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                SizedBox(width: 8.w),
              ],
              Expanded(
                child: Text(
                  selectedText ?? (hintText ?? "Select"),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 14.sp,
                    color: selectedText == null ? hintColor : textColor,
                    fontWeight: selectedText == null
                        ? FontWeight.w400
                        : FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              SizedBox(
                width: 20.w,
                child: Icon(
                  Icons.unfold_more,
                  size: 18.sp,
                  color: context.blackColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openSheet(BuildContext context) async {
    final theme = Theme.of(context);
    final selected = await showModalBottomSheet<T>(
      context: context,
      useSafeArea: true,
      backgroundColor: theme.scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 8.h),
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: theme.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 12.h),
            if (bottomSheetTitle != null) ...[
              Text(
                bottomSheetTitle!,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 8.h),
              Divider(
                height: 1,
                color: theme.dividerColor,
              ),
            ],
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final item = items[i];
                  final label = labelBuilder(item);
                  final isSelected = value != null && item == value;
                  return ListTile(
                    title: Text(
                      label,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: context.blackColor,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(
                            Icons.check_rounded,
                            color: theme.colorScheme.primary,
                          )
                        : null,
                    onTap: () => Navigator.of(ctx).pop(item),
                  );
                },
                separatorBuilder: (_, __) => Divider(
                  height: 1,
                  color: Colors.transparent,
                ),
              ),
            ),
          ],
        );
      },
    );

    onChanged?.call(selected);
  }
}

/// Labeled wrapper used in your forms.
/// Shows a label above the field and an asterisk when required.
class NewCustomLabelDropDown<T> extends StatelessWidget {
  final String labelText;
  final bool isRequired;
  final List<T> items;
  final T? value;
  final Color? fillColor;
  final ValueChanged<T?>? onChanged;
  final LabelBuilder<T> labelBuilder;

  final String? hintText;
  final bool enabled;
  final double radius;

  const NewCustomLabelDropDown({
    super.key,
    required this.labelText,
    required this.items,
    required this.labelBuilder,
    this.value,
    this.fillColor,
    this.onChanged,
    this.hintText,
    this.isRequired = false,
    this.enabled = true,
    this.radius = 10,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CustomText(text: labelText, size: 14.sp, weight: FontWeight.w600),
            if (isRequired) ...[
              SizedBox(width: 4.w),
              CustomText(
                text: "*",
                size: 14.sp,
                color: theme.colorScheme.error,
              ),
            ],
          ],
        ),
        SizedBox(height: 8.h),
        SizedBox(
          width: 1.sw * .45,
          child: NewCustomDropDown<T>(
            items: items,
            value: value,
            onChanged: onChanged,
            labelBuilder: labelBuilder,
            fillColor: fillColor,
            hintText: hintText ?? "Select",
            enabled: enabled,
            radius: radius,
            bottomSheetTitle: labelText,
          ),
        ),
      ],
    );
  }
}
