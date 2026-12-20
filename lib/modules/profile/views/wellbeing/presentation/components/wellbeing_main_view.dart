import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/events/presentation/event_main/view/event_main_view.dart';
import 'package:swipe/modules/goals/presentation/goal_main_view.dart';
import 'package:swipe/modules/home/views/home/widget/home_view_actions_box.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/state/well_being_enum.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/therapist_view_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_get_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/components/discover_main_view.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/components/therapist_dashboard.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/others/therapist_event_main_view.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/others/therapist_goal_main_view.dart';

enum WellBeingTab { event, therapy, goals }

class WellBeingScreen extends HookConsumerWidget {
  final bool backable;
  final bool isTherapist;
  const WellBeingScreen({
    super.key,
    this.backable = true,
    this.isTherapist = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(therapistsViewModelProvider.notifier);
    final state = ref.watch(therapistsViewModelProvider);

    final tab = useState(WellBeingTab.therapy);

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifier.getTherapistsData(
          therapistId: HiveStorage.userId.toString(),
        );
        notifier.getConsultation(
          therapistId: HiveStorage.userId.toString(),
        );
        notifier.getOffers(
          therapistId: HiveStorage.userId.toString(),
        );
        notifier.discoverTherapists();
      });
      return null;
    }, []);

    final appStatus =
        state.therapistGetRes?.data?.firstOrNull?.applicationStatus;
    final status = mapApplicationStatusToTherapyStatus(appStatus);

    Future<void> refreshView() async {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifier.getConsultation(
          therapistId: HiveStorage.userId.toString(),
        );
        notifier.getOffers(
          therapistId: HiveStorage.userId.toString(),
        );
        notifier.discoverTherapists();
      });
    }

    return RefreshIndicator(
      color: context.primaryColor,
      backgroundColor: context.whiteColor,
      onRefresh: refreshView,
      child: Scaffold(
        backgroundColor: context.backgroundColor,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: context.backgroundColor,
          leading: backable
              ? GestureDetector(
                  onTap: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      Get.toNamed(Routes.dashboardScreen);
                    }
                  },
                  child: Padding(
                    padding: EdgeInsets.all(12.w),
                    child: SvgPicture.asset(
                      AppImage.mainBackIcon,
                    ),
                  ),
                )
              : null,
          title: !backable
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      text: "Well-being",
                      size: 24.sp,
                      weight: FontWeight.w700,
                      color: context.blackColor,
                    ),
                    const Spacer(),
                    HomeTopActions(
                      showReload: false,
                      showPreference: false,
                      showMagicAi: true,
                    ),
                  ],
                )
              : CustomText(
                  text: "Well-being",
                  size: 24.sp,
                  weight: FontWeight.w700,
                  color: context.blackColor,
                ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            addVerticalSpacing(20.h),
            _buildCustomTabBar(context, tab),
            Expanded(
              child: _buildTabContent(
                ref: ref,
                currentTab: tab.value,
                therapyStatus: status,
                therapist: state.therapistGetRes?.data?.firstOrNull,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomTabBar(
    BuildContext context,
    ValueNotifier<WellBeingTab> tab,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: Row(
        children: WellBeingTab.values.map((t) {
          final selected = tab.value == t;
          return Expanded(
            child: GestureDetector(
              onTap: () => tab.value = t,
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 5.h),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: selected
                          ? context.primaryColor
                          : context.ashColor.withValues(alpha: .1),
                      width: 2.w,
                    ),
                  ),
                ),
                child: Center(
                  child: CustomText(
                    text: _getTabTitle(t),
                    size: 14.sp,
                    weight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? context.primaryColor : context.ashColor,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTabContent({
    required WellBeingTab currentTab,
    required TherapyApplicationStatus therapyStatus,
    TherapistData? therapist,
    required WidgetRef ref,
  }) {
    switch (currentTab) {
      case WellBeingTab.event:
        return isTherapist == true
            ? TherapistEventMainView(showTitle: false)
            : const EventMainView(showTitle: false);
      case WellBeingTab.therapy:
        return isTherapist == true
            ? therapist?.isPublic == false
                ? TherapyStatusCard(
                    status: therapyStatus,
                    therapist: therapist,
                    ref: ref,
                  )
                : TherapyDashboardView(showTitle: false)
            : TherapyMainView();
      case WellBeingTab.goals:
        return isTherapist == true
            ? TherapisGoalMainView(
                isTherapist: isTherapist,
              )
            : GoalMainView(
                isTherapist: isTherapist,
              );
    }
  }

  String _getTabTitle(WellBeingTab tab) {
    switch (tab) {
      case WellBeingTab.event:
        return "Event";
      case WellBeingTab.therapy:
        return "Therapy";
      case WellBeingTab.goals:
        return "Goals";
    }
  }
}

class TherapyStatusCard extends StatelessWidget {
  final TherapyApplicationStatus status;
  final TherapistData? therapist;
  final WidgetRef? ref;

  const TherapyStatusCard({
    super.key,
    required this.status,
    this.therapist,
    this.ref,
  });

  @override
  Widget build(BuildContext context) {
    final config = TherapyStatusCardConfig.fromStatus(
      context: context,
      status: status,
      therapist: therapist,
      ref: ref,
    );

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: 20.w,
        vertical: 20.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 1.sw,
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: config.backgroundColor,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: SvgPicture.asset(
                    AppImage.wellbeingIllustration,
                    height: 1.sh * .3,
                  ),
                ),
                addVerticalSpacing(20.h),
                CustomText(
                  text: config.title,
                  size: 32.sp,
                  weight: FontWeight.w700,
                  color: config.titleColor,
                ),
                addVerticalSpacing(10.h),
                CustomText(
                  text: config.description,
                  size: 16.sp,
                  weight: FontWeight.w600,
                  color: config.descriptionColor,
                ),
                if (config.buttonText != null && config.onTap != null)
                  Padding(
                    padding: EdgeInsets.only(top: 20.h),
                    child: ElevatedButton(
                      onPressed: config.onTap,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: config.buttonColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: 40.w,
                          vertical: 12.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                      ),
                      child: CustomText(
                        text: config.buttonText!,
                        size: 14.sp,
                        color: config.buttonTextColor ?? context.whiteColor,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                addVerticalSpacing(20.h),
              ],
            ),
          ),
          addVerticalSpacing(30.h),
          CustomText(
            text: "Why Join Us?:",
            weight: FontWeight.w700,
            size: 16.sp,
            color: context.blackColor,
          ),
          addVerticalSpacing(10.h),
          ..._benefits.map(
            (point) => Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CustomText(text: "• "),
                  Expanded(
                    child: CustomText(
                      text: point,
                      size: 14.sp,
                      weight: FontWeight.w400,
                      color: context.textSecondaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<String> get _benefits => [
        "Reach a wider audience seeking therapy across the globe",
        "Manage your sessions & availability via our secure platform",
        "Build your client base with verified, real-time bookings",
        "Get paid securely and on time, with flexible rates",
        "Maintain your professional profile and share insights",
      ];
}
