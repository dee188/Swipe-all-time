import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/constants/string_constants.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';

class ProfileKnowMoreOthersBox extends StatelessWidget {
  final String description;
  const ProfileKnowMoreOthersBox({
    super.key,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: "Prompts",
          color: context.textBlackColor,
          size: 16.sp,
          weight: FontWeight.w700,
        ),
        addVerticalSpacing(5),
        CustomText(
          text: description,
          color: context.ashColor,
          overflow: TextOverflow.clip,
        ),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(vertical: 20.h),
          itemBuilder: (ctx, index) {
            return KnowOthersItemBox(
              label: profileKnowOthers.keys.elementAt(index),
            );
          },
          separatorBuilder: (_, __) => addVerticalSpacing(
            10,
          ),
          itemCount: profileKnowOthers.keys.length,
        ),
      ],
    );
  }
}

class KnowOthersItemBox extends ConsumerWidget {
  final String label;
  const KnowOthersItemBox({
    super.key,
    required this.label,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        ref.read(profileNotifierProvider.notifier).showOthersBottomSheet(label);
      },
      child: Container(
        height: 72.h,
        padding: EdgeInsets.all(20.sp),
        width: double.infinity,
        decoration: BoxDecoration(
          color: context.whiteColor,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomText(
              text: label,
              color: context.textBlackColor,
              size: HelperFunctions.isTabletDevice(context) ? 12.sp : 16.sp,
              weight: FontWeight.w500,
              fontFamily: "Lato",
            ),
            addHorizontalSpacing(10),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: context.textGreyColor,
            ),
          ],
        ),
      ),
    );
  }
}
