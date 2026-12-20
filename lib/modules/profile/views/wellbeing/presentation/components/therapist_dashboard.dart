import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/payment/domain/payment_vm/payment_view_model.dart';
import 'package:swipe/modules/payment/domain/state/payment_state.dart';
import 'package:swipe/modules/payment/presentation/components/wallet_view.dart';
import 'package:swipe/modules/payment/presentation/components/withdrawal_view.dart';
import 'package:swipe/modules/profile/view_model/welbeing_notifier.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/reviews_view_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/therapist_view_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_consult_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_dash_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/others/therapist_chat_page.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/widgets/advert_offers.dart';
import 'package:swipe/res/string_extension.dart';

class TherapyDashboardView extends HookConsumerWidget {
  final bool showTitle;
  const TherapyDashboardView({super.key, this.showTitle = true});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsState = ref.watch(reviewsViewModelProvider);
    final reviewsNotifier = ref.read(reviewsViewModelProvider.notifier);
    final paymentState = ref.watch(paymentViewModelProvider);
    final paymentNotiifer = ref.read(paymentViewModelProvider.notifier);
    final state = ref.watch(therapyDashboardProvider);
    final therapistState = ref.watch(therapistsViewModelProvider);
    final therapistNotifer = ref.read(therapistsViewModelProvider.notifier);

    final therapistData = therapistState.discoverTherapistRes?.data;
    final therapist = therapistData?.therapists?.isNotEmpty == true
        ? therapistData!.therapists?.first
        : null;

    useEffect(() {
      Future.microtask(() async {
        if (context.mounted) {
          await paymentNotiifer.getWallet();
        }
      });
      return null;
    }, const []);

    useEffect(() {
      Future.microtask(() async {
        therapistNotifer.getTherapistsData(
          therapistId: HiveStorage.userId.toString(),
        );
        if (therapist?.id != null) {
          await reviewsNotifier.fetchReviews(therapistId: therapist!.id!);
          await therapistNotifer.getConsultation(
            therapistId: HiveStorage.userId.toString(),
          );
        }
      });
      return null;
    }, [therapist?.id]);

    Future<void> refreshView() async {
      Future.microtask(() async {
        if (context.mounted) {
          await paymentNotiifer.getWallet();
          await therapistNotifer.getOffers(
            therapistId: HiveStorage.userId.toString(),
          );
          await therapistNotifer.getConsultation(
            therapistId: HiveStorage.userId.toString(),
          );
          if (therapist?.id != null) {
            await reviewsNotifier.fetchReviews(
              therapistId: therapist!.id ?? HiveStorage.userId.toString(),
            );
          }
        }
      });
    }

    final isLoading = therapistState.isGetttingTherpistData ||
        therapistState.isLoadingConsultations ||
        therapistState.isGettingOffers ||
        reviewsState.isFetching;
    return Skeletonizer(
      enabled: isLoading,
      child: RefreshIndicator(
        color: context.primaryColor,
        backgroundColor: context.whiteColor,
        onRefresh: refreshView,
        child: Scaffold(
          backgroundColor: context.backgroundColor,
          appBar: (showTitle)
              ? AppBar(
                  backgroundColor: context.backgroundColor,
                  elevation: 0,
                  title: const AppBarTitleText(label: "My Well-being"),
                  centerTitle: false,
                )
              : null,
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
                horizontal: Constants.pageHorizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                addVerticalSpacing(
                  HelperFunctions.isTabletDevice(context)
                      ? 0
                      : AppSpacing.large,
                ),

                /// WALLET HEADER
                sectionHeader(
                  context,
                  "Wallet",
                  "View Wallet",
                  onTap: () {
                    Get.to(() => const WalletView());
                  },
                ),
                addVerticalSpacing(AppSpacing.small),

                _WalletCard(
                  balance: state.walletBalance,
                  paymentState: paymentState,
                ),

                addVerticalSpacing(AppSpacing.medium),

                /// THERAPY PROFILE
                sectionHeader(context, "Therapy profile", "View Ads",
                    onTap: () {
                  Get.toNamed(Routes.therapistAdvertView);
                }),
                addVerticalSpacing(AppSpacing.small),

                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: context.whiteColor,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Column(
                    children: [
                      if (therapist != null) ...[
                        _TherapyProfileCard(
                          name: therapist.fullName ?? "—",
                          titles: therapist.specializations?.join(" | ") ?? "",
                          languages:
                              therapist.languagesSpoken?.join(" | ") ?? "",
                          mode: therapist.sessionModes?.join(", ") ??
                              therapist.consultationType ??
                              "",
                          imageUrl: therapist.avatarFileId ?? '',
                          time: therapist.nextAvailableLabel
                                  ?.replaceAll('-', '|') ??
                              '',
                          date: therapist.nextAvailableUtc != null
                              ? formatDate(therapist.nextAvailableUtc!)
                              : '—',
                        ),
                      ],
                      addVerticalSpacing(AppSpacing.small),
                      _SpecialOfferCard(),
                    ],
                  ),
                ),

                addVerticalSpacing(AppSpacing.large),

                /// SESSIONS
                sectionHeader(
                  context,
                  "Sessions",
                  "See all sessions",
                  onTap: () {
                    Get.toNamed(Routes.consultationHistoryView);
                  },
                ),
                addVerticalSpacing(AppSpacing.small),

                if (therapistState.sessions.isEmpty)
                  Center(
                    child: CustomText(
                      text: "No sessions yet",
                      color: context.ashColor,
                      size: 12.sp,
                    ),
                  )
                else
                  ...therapistState.sessions.map(
                    (session) => _SessionCard(
                      imageUrl: session.userDetails?.profileImg ?? '',
                      session: session,
                    ),
                  ),
                // addVerticalSpacing(AppSpacing.large),

                // /// PAYMENT METHOD
                // sectionHeader(context, "Payment method", "Add Payment method +",
                //     onTap: () {
                //   showSwipeBottomSheet(
                //     context,
                //     canDismiss: true,
                //     showCloseIcon: true,
                //     child: const AddPaymentMethodSheet(),
                //   );
                // }),
                // addVerticalSpacing(AppSpacing.small),

                // ...state.paymentMethods
                //     .map((p) => PaymentMethodTile(method: p)),

                addVerticalSpacing(AppSpacing.large),

                /// REVIEWS
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        addHorizontalSpacing(4),
                        CustomText(
                          text:
                              "${reviewsState.review?.documents?.length ?? 0} reviews",
                          size: 13,
                          weight: FontWeight.w600,
                          color: context.blackColor,
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        Get.toNamed(Routes.allReviewsPage);
                      },
                      child: CustomText(
                        text: "View all",
                        size: 13,
                        color: context.primaryColor,
                      ),
                    ),
                  ],
                ),
                addVerticalSpacing(AppSpacing.small),

                if (reviewsState.isFetching)
                  const Center(child: CircularProgressIndicator())
                else if (reviewsState.review?.documents?.isEmpty ?? true)
                  Center(
                    child: CustomText(
                      text: "No reviews yet",
                      color: context.ashColor,
                      size: 12.sp,
                    ),
                  )
                else
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: List.generate(
                        (reviewsState.review?.documents?.take(2).length ?? 0),
                        (i) {
                          final doc = reviewsState.review!.documents![i]
                              as Map<String, dynamic>;
                          final reviewText = doc["review"] ?? "";
                          final user = doc["user"] ?? "Anonymous";
                          final timeAgo = doc["createdAt"] ?? "";

                          return Expanded(
                            child: _ReviewTile(
                              review: reviewText,
                              user: user,
                              timeAgo: timeAgo,
                            ),
                          );
                        },
                      ).expand((w) sync* {
                        yield w;
                        if (w != reviewsState.review!.documents!.take(2).last) {
                          yield addHorizontalSpacing(10);
                        }
                      }).toList(),
                    ),
                  ),
                addVerticalSpacing(AppSpacing.xLarge),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget sectionHeader(
    BuildContext context,
    String title,
    String actionText, {
    VoidCallback? onTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomText(
          text: title,
          size: 14.sp,
          weight: FontWeight.w600,
          color: context.blackColor,
        ),
        GestureDetector(
          onTap: onTap,
          child: CustomText(
            text: actionText,
            size: 12.sp,
            weight: FontWeight.w600,
            color: HexColor('#BC16F6'),
          ),
        ),
      ],
    );
  }
}

/// ----------------- Widgets -----------------

class _WalletCard extends StatelessWidget {
  final double balance;
  final PaymentViewState paymentState;

  const _WalletCard({
    required this.balance,
    required this.paymentState,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: HexColor("#BC97D6"),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomText(
            text: "\$ ${balance.toStringAsFixed(2)}",
            size: 24.sp,
            weight: FontWeight.w700,
            color: context.whiteColor,
          ),
          SizedBox(width: 10.w),
          InkWell(
            onTap: () {
              Get.to(() => const WithdrawView());
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 10.w,
                vertical: 5.h,
              ),
              decoration: BoxDecoration(
                color: context.whiteColor,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(AppImage.requestWithdraw),
                  CustomText(
                    text: "Request Withdraw",
                    size: 8.sp,
                    weight: FontWeight.w700,
                    color: context.blackColor,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TherapyProfileCard extends StatelessWidget {
  final String name;
  final String titles;
  final String languages;
  final String mode;
  final String imageUrl;
  final String time;
  final String date;

  const _TherapyProfileCard({
    required this.name,
    required this.titles,
    required this.languages,
    required this.mode,
    required this.imageUrl,
    required this.time,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    final userImage = HelperFunctions.getFileUrl(
      fileId: imageUrl,
      bucketId: ApiConstants.profileBucketId,
    );
    return Card(
      elevation: 0,
      color: context.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Row(
          children: [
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
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: GoogleFonts.lato(
                    fontSize: 12.sp,
                    color: context.ashColor,
                    fontWeight: FontWeight.w400,
                  ),
                  children: [
                    TextSpan(
                      text: "$name\n",
                      style: GoogleFonts.lato(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.textBlackColor,
                      ),
                    ),
                    TextSpan(text: "Specialty: "),
                    TextSpan(
                      text: "$titles\n",
                      style: GoogleFonts.lato(
                        color: context.textBlackColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(text: "Languages: "),
                    TextSpan(
                      text: "$languages\n",
                      style: GoogleFonts.lato(
                        color: context.textBlackColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(text: "Session Mode: "),
                    TextSpan(
                      text: "$mode\n",
                      style: GoogleFonts.lato(
                        color: context.textBlackColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(text: "Date: "),
                    TextSpan(
                      text: time.toUpperCase(),
                      style: GoogleFonts.lato(
                        color: HexColor('#BC97D6'),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecialOfferCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: HexColor("#BC97D6"),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: "Got Special offers?",
                  size: 20.sp,
                  weight: FontWeight.w700,
                  color: context.whiteColor,
                ),
                addVerticalSpacing(6),
                CustomText(
                  text:
                      "A curated collection of practical tools, resources, and guides designed to support your personal growth, emotional well-being, and mental clarity—anytime you need it.",
                  size: 12.sp,
                  weight: FontWeight.w600,
                  color: context.whiteColor,
                ),
                addVerticalSpacing(12),
                GestureDetector(
                  onTap: () => _showAddOfferSheet(context),
                  child: Container(
                    width: 1.sw * .4,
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
                      "Add special offer",
                      style: TextStyle(
                        color: context.whiteColor,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          SvgPicture.asset(
            AppImage.gotOfferIcon,
          ),
        ],
      ),
    );
  }

  void _showAddOfferSheet(BuildContext context) {
    showSwipeBottomSheet(
      context,
      canDismiss: true,
      showCloseIcon: true,
      child: const AddOfferSheet(),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final String imageUrl;
  final Consultation session;

  const _SessionCard({
    required this.session,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final userName = session.userDetails?.name ?? "Client";
    final mode = session.mode ?? "—";
    final status = session.status?.toTitleCase ?? "—";
    final startDate = session.startAt != null
        ? DateFormat('EEE, MMM d • h:mm a').format(session.startAt!.toLocal())
        : "N/A";
    final duration = session.offerDetails?.durationMinutes?.toString() ?? "15";

    final statusColor = (session.status ?? '').toLowerCase() == "confirmed"
        ? Colors.green
        : Colors.orange;

    final userImage = HelperFunctions.getFileUrl(
      fileId: imageUrl,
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
      child: Card(
        elevation: 0,
        color: context.whiteColor,
        margin: EdgeInsets.only(bottom: 12.h),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.lato(
                      fontSize: 12.sp,
                      color: context.ashColor,
                      fontWeight: FontWeight.w400,
                    ),
                    children: [
                      TextSpan(
                        text: "$userName\n",
                        style: GoogleFonts.lato(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: context.textBlackColor,
                        ),
                      ),
                      const TextSpan(text: "Mode: "),
                      TextSpan(
                        text: "$mode\n",
                        style: GoogleFonts.lato(
                          color: context.textBlackColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const TextSpan(text: "Date: "),
                      TextSpan(
                        text: "$startDate\n",
                        style: GoogleFonts.lato(
                          color: context.textBlackColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const TextSpan(text: "Duration: "),
                      TextSpan(
                        text: "$duration mins\n",
                        style: GoogleFonts.lato(
                          color: context.textBlackColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const TextSpan(text: "Status: "),
                      TextSpan(
                        text: status,
                        style: GoogleFonts.lato(
                          color: statusColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PaymentMethodTile extends StatelessWidget {
  final PaymentMethod method;
  const PaymentMethodTile({super.key, required this.method});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: context.whiteColor,
      margin: EdgeInsets.only(bottom: 8.h),
      child: ListTile(
        leading: const Icon(Icons.account_balance),
        title: CustomText(
          text: method.holder,
          weight: FontWeight.w700,
        ),
        subtitle: CustomText(
          text: "${method.account} - ${method.bank}",
          size: 12.sp,
          color: context.ashColor,
        ),
        trailing: IconButton(
          icon: const Icon(
            CupertinoIcons.trash,
            color: Colors.red,
          ),
          onPressed: () {
            // delete payment method
          },
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final String review;
  final String user;
  final String timeAgo;
  const _ReviewTile({
    required this.review,
    required this.user,
    required this.timeAgo,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: context.whiteColor,
      child: ListTile(
        title: CustomText(
          text: review,
          size: 13,
          color: context.textBlackColor,
        ),
        subtitle: CustomText(
          text: "$user · $timeAgo",
          size: 11,
          color: context.ashColor,
        ),
      ),
    );
  }
}
