import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/therapist_view_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_consult_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/others/therapist_chat_page.dart';
import 'package:swipe/res/string_extension.dart';

class ConsultationHistoryView extends HookConsumerWidget {
  const ConsultationHistoryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final therapistState = ref.watch(therapistsViewModelProvider);
    final therapistNotifer = ref.read(therapistsViewModelProvider.notifier);
    final sessions = therapistState.sessions;

    final now = DateTime.now();

    final pending = sessions
        .where((s) => (s.status ?? '').toLowerCase() == 'pending')
        .toList();

    final active = sessions
        .where((s) =>
            (s.status ?? '').toLowerCase() == 'confirmed' &&
            s.startAt != null &&
            s.startAt!.isAfter(now))
        .toList();

    final past = sessions
        .where((s) =>
            s.endAt != null &&
            s.endAt!.isBefore(now) &&
            (s.status ?? '').toLowerCase() != 'cancelled')
        .toList();

    Future<void> refreshView() async {
      Future.microtask(() async {
        if (context.mounted) {
          await therapistNotifer.getConsultation(
            therapistId: HiveStorage.userId.toString(),
          );
        }
      });
    }

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              Get.toNamed(Routes.therapistDashboard);
            }
          },
          child: Padding(
            padding: EdgeInsets.all(12.w),
            child: SvgPicture.asset(
              AppImage.mainBackIcon,
            ),
          ),
        ),
        title: const AppBarTitleText(label: "Consultations"),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        color: context.primaryColor,
        onRefresh: refreshView,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding:
              EdgeInsets.symmetric(horizontal: Constants.pageHorizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              addVerticalSpacing(AppSpacing.medium),
              _Section(
                title: "Pending Sessions",
                children: pending.isEmpty
                    ? [_emptyState(context, "No pending sessions")]
                    : pending
                        .map((s) => _ConsultationCard(session: s))
                        .toList(),
              ),
              addVerticalSpacing(AppSpacing.medium),
              _Section(
                title: "Upcoming Sessions",
                children: active.isEmpty
                    ? [_emptyState(context, "No upcoming sessions")]
                    : active.map((s) => _ConsultationCard(session: s)).toList(),
              ),
              addVerticalSpacing(AppSpacing.medium),
              _Section(
                title: "Past Sessions",
                children: past.isEmpty
                    ? [_emptyState(context, "No past sessions")]
                    : past.map((s) => _ConsultationCard(session: s)).toList(),
              ),
              addVerticalSpacing(AppSpacing.large),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context, String text) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: CustomText(
          text: text,
          size: 12.sp,
          color: context.ashColor,
        ),
      ),
    );
  }
}

/// ===== UI bits

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: title,
          size: 13,
          weight: FontWeight.w700,
          color: context.blackColor,
        ),
        addVerticalSpacing(10),
        ...children,
      ],
    );
  }
}

class _ConsultationCard extends StatelessWidget {
  final Consultation session;
  const _ConsultationCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final userName = session.userDetails?.name ?? "Client";
    final mode = session.mode ?? "—";
    final duration = session.offerDetails?.durationMinutes?.toString() ?? "—";
    final status = (session.status ?? "pending").toLowerCase();
    final Color statusColor;
    if (status == "confirmed") {
      statusColor = Colors.green;
    } else if (status == "pending") {
      statusColor = Colors.orange;
    } else if (status == "cancelled") {
      statusColor = Colors.red;
    } else {
      statusColor = Colors.grey;
    }

    final userImage = HelperFunctions.getFileUrl(
      fileId: session.userDetails?.profileImg ?? "",
      bucketId: ApiConstants.profileBucketId,
    );

    return GestureDetector(
      onTap: () {
        Get.to(
          () => TherapistChatPage(
            userImage: userImage,
            userName: userName,
            duration: duration,
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        decoration: BoxDecoration(
          color: context.whiteColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .05),
              blurRadius: 12.r,
              offset: const Offset(0, 4),
            ),
          ],
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(12.w),
          child: Row(
            children: [
              // Avatar (therapist placeholder or user avatar)
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: SwipeImageWidget(
                  imageUrl: userImage,
                  allowFullScreen: true,
                  usePlaceholder: true,
                  fit: BoxFit.cover,
                  width: 60.w,
                  height: 80.h,
                ),
              ),
              addHorizontalSpacing(12),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name
                    CustomText(
                      text: userName,
                      size: 16.sp,
                      weight: FontWeight.w700,
                      color: context.blackColor,
                    ),
                    addVerticalSpacing(6),

                    // Duration (Hour/s)
                    _meta(
                      "Hour(s):",
                      _formatDuration(
                          session.offerDetails?.durationMinutes ?? 0),
                      context,
                      context.textBlackColor,
                    ),

                    // Languages
                    // _meta(
                    //   "Languages:",
                    //   "English | Hindi",
                    //   context,
                    //   context.textBlackColor,
                    // ),

                    // Mode
                    _meta(
                      "Session Mode:",
                      mode,
                      context,
                      context.textBlackColor,
                    ),

                    // Date
                    _meta(
                      "Date:",
                      _formatDateRange(
                        session.startAt.toString(),
                        session.endAt.toString(),
                        session.timezone,
                      ),
                      context,
                      HexColor('#BC97D6'),
                    ),

                    // Status
                    addVerticalSpacing(6),
                    Row(
                      children: [
                        CustomText(
                          text: "Status:",
                          size: 12.sp,
                          color: context.ashColor,
                        ),
                        addHorizontalSpacing(6),
                        _StatusPill(
                          text: session.status?.toTitleCase ?? "Pending",
                          color: statusColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _meta(
    String k,
    String v,
    BuildContext context,
    Color color,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4.h),
      child: Row(
        children: [
          CustomText(text: k, size: 12, color: context.ashColor),
          addHorizontalSpacing(6),
          Expanded(
            child: CustomText(
              text: v,
              size: 12.sp,
              color: color,
              weight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int minutes) {
    if (minutes >= 60) {
      final hours = (minutes / 60).round();
      return "$hours hour${hours > 1 ? 's' : ''}";
    }
    return "$minutes mins";
  }

  String _formatDateRange(String? startAt, String? endAt, String? tz) {
    if (startAt == null || endAt == null) return "N/A";
    final start = DateTime.parse(startAt).toLocal();
    final end = DateTime.parse(endAt).toLocal();

    final dateStr =
        "${DateFormat('EEE, MMM dd yyyy').format(start)} | ${DateFormat('h:mma').format(start)} - ${DateFormat('h:mma').format(end)}";

    return dateStr;
  }
}

class _StatusPill extends StatelessWidget {
  final String text;
  final Color color;
  const _StatusPill({
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(20.r),
        // border: Border.all(color: color),
      ),
      child: CustomText(
        text: text,
        size: 10.sp,
        weight: FontWeight.w700,
        color: color,
      ),
    );
  }
}
