import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/discover_therapist_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/widgets/booking_sheets_widget.dart';

class TherapistCardVerticalBox extends HookConsumerWidget {
  final DiscoverTherapistList therapist;
  const TherapistCardVerticalBox({super.key, required this.therapist});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avatarUrl = HelperFunctions.getFileUrl(
      fileId: therapist.avatarFileId ?? '',
      bucketId: ApiConstants.profileBucketId,
    );

    return Container(
      width: 1.sw,
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: context.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: context.primaryColor.withValues(alpha: .05),
            blurRadius: 10.r,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: SwipeImageWidget(
                  imageUrl: avatarUrl,
                  width: 60.w,
                  height: 80.h,
                  fit: BoxFit.cover,
                  usePlaceholder: true,
                  allowFullScreen: true,
                ),
              ),
              addHorizontalSpacing(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: therapist.fullName ?? 'No Name',
                      weight: FontWeight.w700,
                      size: 16,
                      color: context.blackColor,
                    ),
                    addVerticalSpacing(2),
                    Row(
                      children: List.generate(
                        4,
                        (index) => const Icon(Icons.star,
                            size: 14, color: Colors.orange),
                      ),
                    ),
                    addVerticalSpacing(4),
                    CustomText(
                      text: therapist.priceDisplay != null
                          ? therapist.priceDisplay!
                          : "\$${((therapist.rateCentsPerHour ?? 0) / 100).toStringAsFixed(2)}/hr",
                      size: 14.sp,
                      weight: FontWeight.w700,
                      color: context.blackColor,
                    ),
                    addVerticalSpacing(4),
                    // Details
                    RichText(
                      text: TextSpan(
                        style: GoogleFonts.lato(
                          fontSize: 12.sp,
                          color: context.ashColor,
                        ),
                        children: [
                          TextSpan(
                            text: "Specialty: ",
                            style: GoogleFonts.lato(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w400,
                              color: context.ashColor,
                            ),
                          ),
                          TextSpan(
                            text:
                                therapist.specializations?.join(' | ') ?? 'N/A',
                            style: GoogleFonts.lato(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w400,
                                color: context.textBlackColor),
                          ),
                          TextSpan(
                            text: "\nLanguages: ",
                            style: GoogleFonts.lato(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w400,
                              color: context.ashColor,
                            ),
                          ),
                          TextSpan(
                            text:
                                therapist.languagesSpoken?.join(' | ') ?? 'N/A',
                            style: GoogleFonts.lato(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w400,
                                color: context.textBlackColor),
                          ),
                          TextSpan(
                            text: "\nSession Mode: ",
                            style: GoogleFonts.lato(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w400,
                              color: context.ashColor,
                            ),
                          ),
                          TextSpan(
                            text: therapist.sessionModes?.join(' | ') ?? 'N/A',
                            style: GoogleFonts.lato(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w400,
                              color: context.textBlackColor,
                            ),
                          ),
                          TextSpan(
                            text: "\nNext Available: ",
                            style: GoogleFonts.lato(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w400,
                              color: context.ashColor,
                            ),
                          ),
                          TextSpan(
                            text: therapist.nextAvailableLabel ?? 'N/A',
                            style: GoogleFonts.lato(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w400,
                              color: HexColor("#A786BE"),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          addVerticalSpacing(15),

          // Buttons
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Get.toNamed(
                      Routes.therapistProfileView,
                      arguments: therapist,
                    );
                  },
                  child: Container(
                    width: 1.sw * .3,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 5.h,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(
                        width: 1.w,
                        color: context.primaryColor,
                      ),
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                    child: Text(
                      "View Profile",
                      style: GoogleFonts.lato(
                        color: context.primaryColor,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
              addHorizontalSpacing(10),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    openBookingDisclaimerSheet(context, therapist);
                  },
                  child: Container(
                    width: 1.sw * .3,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 5.h,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: context.primaryColor,
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                    child: Text(
                      "Book Session",
                      style: GoogleFonts.lato(
                        color: context.whiteColor,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
