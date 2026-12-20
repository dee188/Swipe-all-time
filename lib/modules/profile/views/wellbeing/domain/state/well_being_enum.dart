import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/therapist_view_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_get_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/widgets/disclaimer_sheet.dart';

enum TherapyApplicationStatus {
  underReview,
  approved,
  rejected,
  submitted,
  notDone,
}

TherapyApplicationStatus mapApplicationStatusToTherapyStatus(String? status) {
  switch (status?.toLowerCase()) {
    case 'under_review':
      return TherapyApplicationStatus.underReview;
    case 'approved':
      return TherapyApplicationStatus.approved;
    case 'rejected':
      return TherapyApplicationStatus.rejected;
    case 'submitted':
      return TherapyApplicationStatus.submitted;
    case 'not_done':
      return TherapyApplicationStatus.notDone;
    default:
      return TherapyApplicationStatus.notDone;
  }
}

class TherapyStatusCardConfig {
  final Color backgroundColor;
  final String title;
  final String description;
  final Color titleColor;
  final Color descriptionColor;
  final String? buttonText;
  final Color? buttonColor;
  final Color? buttonTextColor;
  final VoidCallback? onTap;

  TherapyStatusCardConfig({
    required this.backgroundColor,
    required this.title,
    required this.description,
    required this.titleColor,
    required this.descriptionColor,
    this.buttonText,
    this.buttonColor,
    this.buttonTextColor,
    this.onTap,
  });

  factory TherapyStatusCardConfig.fromStatus({
    required BuildContext context,
    required TherapyApplicationStatus status,
    TherapistData? therapist,
    WidgetRef? ref, // Accept ref optionally for Riverpod access
  }) {
    switch (status) {
      case TherapyApplicationStatus.notDone:
        return TherapyStatusCardConfig(
          backgroundColor: HexColor("#BC97D6"),
          title: "Join Our Network of Trusted Therapists",
          description:
              "Are you a certified therapist or mental health professional? We're expanding our platform — and we want you on board.",
          titleColor: context.whiteColor,
          descriptionColor: context.whiteColor,
          buttonText: "Get started",
          buttonColor: HexColor("#32174C"),
          buttonTextColor: context.whiteColor,
          onTap: () {
            Get.back();
            openDisclaimerBottomSheet(context);
          },
        );
      case TherapyApplicationStatus.underReview:
        return TherapyStatusCardConfig(
          backgroundColor: HexColor("#F8E6A3"),
          title: "Under review",
          description:
              "Your request is under review. You will get a mail regarding the state of your request shortly.",
          titleColor: context.blackColor,
          descriptionColor: context.blackColor,
        );
      case TherapyApplicationStatus.submitted:
        return TherapyStatusCardConfig(
          backgroundColor: HexColor("#F8E6A3"),
          title: "Under review",
          description:
              "Your request is under review. You will get a mail regarding the state of your request shortly.",
          titleColor: context.blackColor,
          descriptionColor: context.blackColor,
        );

      case TherapyApplicationStatus.approved:
        return TherapyStatusCardConfig(
          backgroundColor: HexColor("#16F66F"),
          title: "Your request has been approved",
          description: "Congratulations!!! You can now take direct bookings.",
          titleColor: context.blackColor,
          descriptionColor: context.blackColor,
          buttonText: "Go-live",
          buttonColor: context.whiteColor,
          buttonTextColor: HexColor("#32174C"),
          onTap: () {
            if (ref != null) {
              final notifier = ref.read(therapistsViewModelProvider.notifier);
              notifier.goLive(therapistId: HiveStorage.userId.toString());
            }
            Get.toNamed(Routes.therapistDashboard);
          },
        );

      case TherapyApplicationStatus.rejected:
        return TherapyStatusCardConfig(
          backgroundColor: HexColor("#F8A2A3"),
          title: "Your request has been rejected",
          description:
              "After careful review, we regret to inform you that your request has not been approved at this time.",
          titleColor: context.blackColor,
          descriptionColor: context.blackColor,
        );
    }
  }
}

void openDisclaimerBottomSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: .55),
    builder: (ctx) {
      final isTablet = HelperFunctions.isTabletDevice(ctx);

      return FractionallySizedBox(
        heightFactor: .8,
        child: SwipeDisclaimerBox(
          onClose: () => Navigator.of(ctx).pop(),
          attachment: Column(
            children: [
              SwipeButton(
                width: 1.sw,
                text: "Agree & continue",
                textColor: ThemeColors.textWhiteColor,
                color: ThemeColors.secondaryColor,
                textFontWeight: FontWeight.w600,
                textSize: isTablet ? 10.sp : 16.sp,
                onClick: () {
                  if (Navigator.of(ctx).canPop()) Navigator.of(ctx).pop();
                  Get.toNamed(Routes.therapistProfileSetup);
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

enum ConsultationStatus {
  pending,
  active,
  past,
}

extension ConsultationStatusX on ConsultationStatus {
  /// Human readable label
  String get label {
    switch (this) {
      case ConsultationStatus.pending:
        return "Pending...";
      case ConsultationStatus.active:
        return "Active";
      case ConsultationStatus.past:
        return "Past";
    }
  }

  /// Color per status
  Color color(BuildContext context) {
    switch (this) {
      case ConsultationStatus.pending:
        return Colors.orange;
      case ConsultationStatus.active:
        return Colors.green;
      case ConsultationStatus.past:
        return context.ashColor;
    }
  }
}
