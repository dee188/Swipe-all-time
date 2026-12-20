import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/therapist_view_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/discover_therapist_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/widgets/disclaimer_sheet.dart';

class SessionModeFilterSheet extends StatelessWidget {
  final List<String> options;
  final List<String> selected;
  final Function(String) onToggle;

  const SessionModeFilterSheet({
    super.key,
    required this.options,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: context.backgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: "Filter by session mode",
            weight: FontWeight.w700,
            size: 16.sp,
            color: context.blackColor,
          ),
          addVerticalSpacing(16),
          ...options.map(
            (item) => CheckboxListTile(
              value: selected.contains(item),
              title: Text(item),
              activeColor: context.primaryColor,
              onChanged: (_) => onToggle(item),
            ),
          ),
        ],
      ),
    );
  }
}

class BookingSummarySheet extends ConsumerWidget {
  final String mode;
  final String date;
  final String time;
  final double price;
  final VoidCallback onPay;

  const BookingSummarySheet({
    super.key,
    required this.mode,
    required this.date,
    required this.time,
    required this.price,
    required this.onPay,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tvmState = ref.watch(therapistsViewModelProvider);
    return Scaffold(
      backgroundColor: context.whiteColor,
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          left: 20.w,
          right: 20.w,
          bottom: 20.h,
        ),
        child: SwipeButton(
          text: (price == 0)
              ? 'Book Consultation'
              : "Pay \$${price.toStringAsFixed(2)}",
          onClick: onPay,
          loading: tvmState.isBookingTherapist,
          width: 1.sw,
        ),
      ),
      body: Container(
        padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
        decoration: BoxDecoration(
          color: context.whiteColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox.shrink(),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: CircleAvatar(
                    radius: HelperFunctions.getItemSize(16, 4),
                    backgroundColor: context.greyColor,
                    child: Icon(
                      Icons.close,
                      size: 14.sp,
                      color: context.blackColor,
                    ),
                  ),
                ),
              ],
            ),
            CustomText(
              text: "Booking Summary",
              size: 18.sp,
              weight: FontWeight.w700,
              color: context.blackColor,
            ),
            addVerticalSpacing(10),
            CustomText(
              text: "You can adjust months below",
              size: 14.sp,
              weight: FontWeight.w700,
              color: context.blackColor,
            ),
            addVerticalSpacing(10),
            _summaryRow("Mode:", mode),
            _summaryRow("Date:", date),
            _summaryRow("Time:", time),
            _summaryRow("Pricing:", "\$${price.toStringAsFixed(2)}"),
            addVerticalSpacing(20),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomText(
            text: title,
            size: 14.sp,
            color: Colors.grey,
          ),
          CustomText(
            text: value,
            size: 14.sp,
            weight: FontWeight.w600,
            color: Colors.black,
          ),
        ],
      ),
    );
  }
}

class PackageDetailsSheet extends StatelessWidget {
  final String title;
  final String description;
  final double price;
  final VoidCallback onSelect;

  const PackageDetailsSheet({
    super.key,
    required this.title,
    required this.description,
    required this.price,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: context.backgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: title,
            size: 18.sp,
            weight: FontWeight.w700,
            color: context.blackColor,
          ),
          addVerticalSpacing(12),
          CustomText(
            text: description,
            size: 14.sp,
            color: context.ashColor,
          ),
          addVerticalSpacing(20),
          SwipeButton(
            text: "Select for \$${price.toStringAsFixed(2)}",
            onClick: onSelect,
            width: double.infinity,
          ),
        ],
      ),
    );
  }
}

void openBookingDisclaimerSheet(
    BuildContext context, DiscoverTherapistList therapist) {
  showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: .55),
    builder: (ctx) {
      return FractionallySizedBox(
        heightFactor: .7,
        child: SwipeBookingDisclaimerBox(
          onClose: () => Navigator.of(ctx).pop(),
          attachment: Column(
            children: [
              SwipeButton(
                width: 1.sw,
                text: "Agree & continue",
                textColor: context.primaryColor,
                color: context.secondaryColor,
                textFontWeight: FontWeight.w600,
                textSize:
                    HelperFunctions.isTabletDevice(context) ? 10.sp : 16.sp,
                onClick: () {
                  Navigator.of(ctx).pop();
                  if (ctx.mounted) {
                    Get.toNamed(
                      Routes.bookSessionPage,
                      arguments: therapist,
                    );
                  }
                },
              ),
              addVerticalSpacing(10),
            ],
          ),
        ),
      );
    },
  );
}
