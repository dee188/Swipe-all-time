import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/assets_managment.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';

class ReviewsPage extends StatelessWidget {
  const ReviewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final reviews = List.generate(
      4,
      (_) => Review(
        name: "John Deo",
        date: "3 weeks ago",
        rating: 5,
        comment:
            "If you are willing to publicly commit to a response time frame, use it: Thank you for contacting us; we will respond within three business days.",
        avatarUrl: AppImage.handLogo2, // replace with user avatar
      ),
    );

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        backgroundColor: context.backgroundColor,
        elevation: 0,
        leading: GestureDetector(
          onTap: () {
            Get.back();
          },
          child: SizedBox(
            height: 20.h,
            width: 20.w,
            child: Center(
              child: SvgPicture.asset(
                AppImage.backIcon,
                colorFilter: ColorFilter.mode(
                  context.primaryColor,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
        title: const AppBarTitleText(label: "Reviews"),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overall rating section
            Center(
              child: Column(
                children: [
                  CustomText(
                    text: "4.5",
                    size: 36.sp,
                    weight: FontWeight.w800,
                    color: context.blackColor,
                  ),
                  addVerticalSpacing(6.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      5,
                      (_) => const Icon(Icons.star,
                          color: Colors.orange, size: 20),
                    ),
                  ),
                  addVerticalSpacing(4.h),
                  CustomText(
                    text: "60 reviews",
                    size: 13.sp,
                    color: context.textSecondaryColor,
                  ),
                  addVerticalSpacing(AppSpacing.large),

                  // Rating distribution bars
                  _ratingBar(label: "5.0", value: 0.9, context: context),
                  _ratingBar(label: "4.0", value: 0.5, context: context),
                  _ratingBar(label: "3.0", value: 0.3, context: context),
                  _ratingBar(label: "2.0", value: 0.2, context: context),
                  _ratingBar(label: "1.0", value: 0.1, context: context),
                ],
              ),
            ),
            addVerticalSpacing(AppSpacing.large),

            // Reviews list
            Expanded(
              child: ListView.separated(
                itemCount: reviews.length,
                separatorBuilder: (_, __) => Divider(
                  color: context.borderColor,
                  height: 20.h,
                ),
                itemBuilder: (_, i) {
                  final r = reviews[i];
                  return _ReviewTile(review: r);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ratingBar({
    required String label,
    required double value,
    required BuildContext context,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        children: [
          SizedBox(width: 24.w, child: CustomText(text: label, size: 12.sp)),
          SizedBox(width: 8.w),
          Expanded(
            child: LinearProgressIndicator(
              value: value,
              backgroundColor: context.borderColor,
              color: Colors.orange,
              minHeight: 6.h,
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),
        ],
      ),
    );
  }
}

/// Review data model
class Review {
  final String name;
  final String date;
  final int rating;
  final String comment;
  final String avatarUrl;

  Review({
    required this.name,
    required this.date,
    required this.rating,
    required this.comment,
    required this.avatarUrl,
  });
}

/// Review tile widget
class _ReviewTile extends StatelessWidget {
  final Review review;
  const _ReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Avatar
        CircleAvatar(
          radius: 20.r,
          backgroundImage: AssetImage(review.avatarUrl),
        ),
        addHorizontalSpacing(12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: name + date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    text: review.name,
                    size: 14.sp,
                    weight: FontWeight.w600,
                    color: context.blackColor,
                  ),
                  CustomText(
                    text: review.date,
                    size: 12.sp,
                    color: context.textSecondaryColor,
                  ),
                ],
              ),
              addVerticalSpacing(4.h),
              // Rating stars
              Row(
                children: List.generate(
                  review.rating,
                  (_) => const Icon(Icons.star, size: 14, color: Colors.orange),
                ),
              ),
              addVerticalSpacing(6.h),
              CustomText(
                text: review.comment,
                size: 13.sp,
                color: context.textBlackColor,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
