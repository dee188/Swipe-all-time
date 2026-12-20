import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/self_help_res.dart';

class SelfHelpArticleDetailPage extends StatelessWidget {
  final SelfHelpData article;
  const SelfHelpArticleDetailPage({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    // Choose the image URL — article cover first, fallback to author image
    final imageUrl = (article.imageUrls?.isNotEmpty ?? false)
        ? article.imageUrls!.first
        : article.author?.profileImg;

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        backgroundColor: context.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: CustomText(
          text: 'Article',
          size: 18.sp,
          weight: FontWeight.w600,
          color: context.blackColor,
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------------- COVER IMAGE ----------------
            if (imageUrl != null && imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: SwipeImageWidget(
                  imageUrl: imageUrl,
                  usePlaceholder: true,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 220.h,
                ),
              ),
            addVerticalSpacing(16),

            // ---------------- TITLE ----------------
            CustomText(
              text: article.title ?? 'Untitled',
              size: 20.sp,
              weight: FontWeight.w700,
              color: context.textBlackColor,
            ),
            addVerticalSpacing(10),

            // ---------------- AUTHOR + DATE ----------------
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ✅ Fixed circular avatar sizing
                ClipOval(
                  child: SizedBox(
                    width: 40.h,
                    height: 40.h,
                    child: SwipeImageWidget(
                      imageUrl: article.author?.profileImg ?? '',
                      usePlaceholder: true,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                addHorizontalSpacing(10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: article.author?.name ?? 'Unknown Author',
                      size: 14.sp,
                      weight: FontWeight.w600,
                      color: context.textBlackColor,
                    ),
                    if (article.updatedAt != null)
                      CustomText(
                        text: HelperFunctions.formatCustomDate(
                            article.updatedAt!),
                        size: 12.sp,
                        color: Colors.grey,
                      ),
                  ],
                ),
              ],
            ),

            addVerticalSpacing(20),

            // ---------------- HTML CONTENT ----------------
            Html(
              data: article.content ?? '',
              style: {
                "body": Style(
                  fontFamily: 'Lato',
                  fontSize: FontSize(14.sp),
                  color: context.textBlackColor,
                  lineHeight: LineHeight.number(1.6),
                  margin: Margins.zero,
                  padding: HtmlPaddings.zero,
                ),
                "p": Style(
                  margin: Margins.only(bottom: 10),
                ),
                "br": Style(height: Height(0)),
              },
            ),
          ],
        ),
      ),
    );
  }
}
