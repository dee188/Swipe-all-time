import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/audio_handler/audio_info_state.dart';
import 'package:swipe/core/audio_handler/audio_provider.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/cores/others/logger_service.dart';

import 'core_widget_exporter.dart';
import 'spacer.dart';

class CustomRadioSelectorBuilder extends StatelessWidget {
  final List<String> items;
  final Function(String) onSelected;
  final List<String>? activeItems;
  const CustomRadioSelectorBuilder({
    super.key,
    required this.items,
    required this.onSelected,
    this.activeItems,
  });

  @override
  Widget build(BuildContext context) {
    log.d(":::The active items are ::: $activeItems");
    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.symmetric(vertical: 25.h),
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (ctx, index) {
        final String item = items[index];
        return GestureDetector(
          onTap: () => onSelected(item),
          child: RadioItemBox(
            label: item,
            isSelected: activeItems?.contains(item) ?? false,
          ),
        );
      },
      separatorBuilder: (_, index) => addVerticalSpacing(20),
      itemCount: items.length,
    );
  }
}

class RadioItemBox extends ConsumerWidget {
  final String label;
  final bool isSelected;
  final double? spacer;
  const RadioItemBox({
    super.key,
    required this.label,
    required this.isSelected,
    this.spacer,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AudioInfoState audioState = ref.watch(audioPlayerProvider);
    bool haveAudio =
        audioState.audioCentricRecords?.containsKey(label) ?? false;
    return Stack(
      children: [
        Container(
          height: context.isSmallDevice ? 45.h : 50.h,
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          decoration: BoxDecoration(
            color: isSelected ? context.whiteColor : context.whiteColor,
            borderRadius: BorderRadius.circular(60.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                text: label,
                color: isSelected ? context.primaryColor : context.blackColor,
                size: HelperFunctions.isTabletDevice(context) ? 10.sp : 16.sp,
                fontFamily: "Lato",
              ),
              if (spacer != null) addHorizontalSpacing(spacer!),
              Container(
                padding: EdgeInsets.all(1.sp),
                decoration: BoxDecoration(
                  color: context.whiteColor,
                  border: Border.all(
                    color: isSelected
                        ? context.secondaryColor
                        : context.whiteColor,
                    width: 1.w,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Container(
                  height: 15.h,
                  width: 15.w,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? context.secondaryColor
                        : context.whiteColor,
                    border: Border.all(
                      color: isSelected ? context.whiteColor : context.ashColor,
                      width: 1.w,
                    ),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (haveAudio)
          Positioned(
            top: 10.h,
            right: 50.w,
            child: SvgPicture.asset(
              AppImage.soundIcon,
              height: 12.h,
              colorFilter: ColorFilter.mode(
                context.purpleColor,
                BlendMode.srcIn,
              ),
            ),
          ),
      ],
    );
  }
}

class SelectableChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const SelectableChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Chip(
        label: CustomText(
          text: label,
          color: isSelected ? context.primaryColor : context.blackColor,
          size: HelperFunctions.isTabletDevice(context) ? 10.sp : 16.sp,
          fontFamily: "Lato",
        ),
        backgroundColor: isSelected
            ? context.primaryColor.withValues(alpha: .2)
            : context.greyColor.withValues(alpha: .4),
        side: BorderSide(
          color: isSelected ? context.primaryColor : context.ashColor,
        ),
      ),
    );
  }
}

class CustomCheckbox extends StatelessWidget {
  final bool isChecked;
  final VoidCallback onTap;
  final double size;
  final Color activeColor;
  final Color borderColor;
  final Widget? label;

  const CustomCheckbox({
    super.key,
    required this.isChecked,
    required this.onTap,
    this.size = 24,
    this.activeColor = Colors.blue,
    this.borderColor = Colors.grey,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: isChecked ? activeColor : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: isChecked ? activeColor : borderColor,
                width: 2,
              ),
            ),
            child: isChecked
                ? Icon(
                    Icons.check,
                    size: size * 0.6,
                    color: Colors.white,
                  )
                : null,
          ),
          if (label != null) ...[
            SizedBox(width: 8),
            label!,
          ],
        ],
      ),
    );
  }
}

class MultiSelectOptionList extends ConsumerWidget {
  final String title;
  final List<String> items;
  final Function(String) onSelected;
  final List<String>? activeItems;

  const MultiSelectOptionList({
    super.key,
    required this.title,
    required this.items,
    required this.onSelected,
    required this.activeItems,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSelection = activeItems ?? [];

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items.map((option) {
          final isChecked = currentSelection.contains(option);

          return Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              decoration: BoxDecoration(
                color: context.whiteColor,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: isChecked
                      ? context.greyColor.withValues(alpha: .4)
                      : Colors.transparent,
                ),
              ),
              child: CheckboxListTile(
                value: isChecked,
                controlAffinity: ListTileControlAffinity.trailing,
                contentPadding: EdgeInsets.zero,
                activeColor: context.primaryColor,
                checkColor: context.whiteColor,
                title: CustomText(
                  text: option,
                  color: context.blackColor,
                  size: HelperFunctions.isTabletDevice(context) ? 10.sp : 16.sp,
                  fontFamily: "Lato",
                ),
                onChanged: (_) => onSelected(option),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
