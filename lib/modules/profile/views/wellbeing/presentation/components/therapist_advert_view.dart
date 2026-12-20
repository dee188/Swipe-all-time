import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/loading_widget.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/view_model/welbeing_notifier.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/reviews_view_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/state/therapist_state.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/therapist_view_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_get_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_offer_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/widgets/advert_offers.dart';

class TherapistAdvertView extends HookConsumerWidget {
  const TherapistAdvertView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsState = ref.watch(reviewsViewModelProvider);

    final therapistState = ref.watch(therapistsViewModelProvider);
    final List<OffersData> specialOffers =
        therapistState.offersModelRes?.data ?? const <OffersData>[];

    // Grab detailed therapist data from API response
    final TherapistData? therapist =
        therapistState.therapistGetRes?.data?.isNotEmpty == true
            ? therapistState.therapistGetRes!.data!.first
            : null;

    final sessions = therapistState.discoverTherapistRes?.data;

    final avatar = HelperFunctions.getFileUrl(
      fileId: therapist?.avatarFileId ?? '',
      bucketId: ApiConstants.profileBucketId,
    );

    final durationInHours = useState<int>(1);
    final selectedPackageIndex = useState<int?>(null);
    final selectedPrice = useState<double>(0.0);
    final isLoading = therapistState.isGetttingTherpistData ||
        therapistState.isLoadingConsultations ||
        therapistState.isGettingOffers ||
        reviewsState.isFetching;
    return Skeletonizer(
      enabled: isLoading,
      child: Scaffold(
        backgroundColor: context.backgroundColor,
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          title: const AppBarTitleText(label: "Therapy Advert"),
          centerTitle: false,
        ),
        bottomNavigationBar: Container(
          color: context.backgroundColor,
          padding: EdgeInsets.fromLTRB(
            Constants.pageHorizontalPadding,
            10,
            Constants.pageHorizontalPadding,
            20,
          ),
          child: SwipeButton(
            text: "Edit profile",
            width: 1.sw,
            onClick: () {
              if (therapist != null) {
                // hydrate providers with therapist data before navigating
                final ref = ProviderScope.containerOf(context);

                // Personal
                ref.read(personalProfileProvider.notifier).update({
                  'fullName': therapist.fullName,
                  'dob': therapist.dateOfBirth,
                  'gender': '',
                  'address': therapist.residentialAddress,
                  'country': therapist.countryOfPractice,
                  'state': therapist.stateOfPractice,
                });

                // Professional
                ref.read(professionalInfoProvider.notifier).update({
                  'title': therapist.professionalTitle,
                  'years': therapist.yearsOfExperience,
                  'specialisations': therapist.specializations ?? [],
                  'languages': therapist.languagesSpoken ?? [],
                  'consultType': therapist.consultationType,
                  // 'availability': sessions?.availabilityWindow,
                  'rate': therapist.rateCentsPerHour == 0
                      ? null
                      : (therapist.rateCentsPerHour! / 100).toString(),
                });

                // Credentials
                ref.read(credentialsProvider.notifier).update({
                  'highestQual': therapist.highestQualification,
                  'licenseNumber': therapist.licenseCertNumber,
                  'issuingBody': therapist.issuingBody,
                  // NOTE: licenseFiles & identityFiles can’t be prefilled easily
                });

                // Approach
                ref.read(therapyApproachProvider.notifier).update({
                  'approaches': therapist.therapeuticApproach,
                  'prompt': therapist.clientPromptExamples,
                  'sessionModes':
                      sessions?.therapists?.first.sessionModes ?? [],
                  'crisisResponse':
                      therapist.acceptsEmergencyOrCrisis == true ? "Yes" : "No",
                });

                // 👇 Navigate into stepper
                Get.toNamed(
                  // Routes.therapistProfessionSetup,
                  Routes.therapistProfileSetup,
                  arguments: therapist,
                );
              }
            },
          ),
        ),
        body: SingleChildScrollView(
          padding:
              EdgeInsets.symmetric(horizontal: Constants.pageHorizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              addVerticalSpacing(AppSpacing.medium),

              // Cover / hero
              ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: Center(
                  child: SwipeImageWidget(
                    imageUrl: avatar,
                    fit: BoxFit.cover,
                    usePlaceholder: true,
                    allowFullScreen: true,
                    height: 180.h,
                    width: 1.sw,
                  ),
                ),
              ),
              addVerticalSpacing(AppSpacing.medium),

              // Name + rate
              Row(
                children: [
                  Expanded(
                    child: CustomText(
                      text: therapist?.fullName ?? "—",
                      size: 18,
                      weight: FontWeight.w800,
                      color: context.blackColor,
                    ),
                  ),
                  Row(
                    children: [
                      CustomText(
                        text: (therapist?.rateCentsPerHour == 0)
                            ? 'Free'
                            : "\$${((therapist?.rateCentsPerHour ?? 0) / 100).toStringAsFixed(2)}",
                        size: 16.sp,
                        weight: FontWeight.w700,
                        color: context.blackColor,
                      ),
                      if ((therapist?.rateCentsPerHour ?? 0) > 0) ...[
                        addHorizontalSpacing(4.w),
                        CustomText(
                          text: "/hr",
                          size: 12,
                          color: context.ashColor,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              addVerticalSpacing(AppSpacing.medium),

// KV rows
              _kv(
                context,
                "Specialty:",
                therapist?.specializations?.join(" | ") ?? "—",
              ),
              _kv(
                context,
                "Years of Experience:",
                "${therapist?.yearsOfExperience ?? 0} years",
              ),
              _kv(
                context,
                "Languages:",
                therapist?.languagesSpoken?.join(" | ") ?? "—",
              ),
              _kv(
                context,
                "Session Mode:",
                therapist?.consultationType ?? "—",
              ),
              _kv(
                context,
                "Next Available:",
                "—", // no field in TherapistGetRes yet
                valueColor: context.primaryColor,
              ),

              addVerticalSpacing(AppSpacing.large),

              // Special package
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    text: "Special package",
                    size: 15,
                    weight: FontWeight.w700,
                    color: context.blackColor,
                  ),
                  GestureDetector(
                    onTap: () => _showAddOfferSheet(context),
                    child: CustomText(
                      text: "Add offer",
                      size: 13,
                      color: context.primaryColor,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              addVerticalSpacing(AppSpacing.small),

              if (specialOffers.isEmpty)
                _SpecialOfferPromo(onTap: () => _showAddOfferSheet(context))
              else ...[
                _buildPackageSelectorFromOffers(
                  context: context,
                  therapistState: therapistState,
                  offers: specialOffers,
                  selectedPackageIndex: selectedPackageIndex,
                  durationInHours: durationInHours,
                  selectedPrice: selectedPrice,
                ),
              ],

              addVerticalSpacing(AppSpacing.large),

              // Things you can ask me
              CustomText(
                text: "Things you can ask me:",
                size: 16,
                weight: FontWeight.w800,
                color: context.blackColor,
              ),
              addVerticalSpacing(AppSpacing.medium),
              ..._bullets.map((b) => _bullet(b)),

              addVerticalSpacing(AppSpacing.large),

              /// Rating & Reviews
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
                        size: 12.sp,
                        weight: FontWeight.w600,
                        color: context.blackColor,
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      Get.toNamed(
                        Routes.allReviewsPage,
                        arguments: therapist,
                      );
                    },
                    child: CustomText(
                      text: "View all",
                      size: 12.sp,
                      color: context.primaryColor,
                    ),
                  ),
                ],
              ),
              addVerticalSpacing(AppSpacing.small),

              if (reviewsState.isFetching)
                Center(child: LoadingWidget(color: context.primaryColor))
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _kv(BuildContext context, String k, String v, {Color? valueColor}) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
      margin: EdgeInsets.only(bottom: 8.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: HexColor("#ECECEC")),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          ConstrainedBox(
            constraints: BoxConstraints(minWidth: 100.w),
            child: CustomText(
              text: k,
              size: 12.sp,
              overflow: TextOverflow.ellipsis,
              color: HexColor("#7A7A7A"),
              letterSpacing: 0.3,
            ),
          ),

          addHorizontalSpacing(8),

          // Value (wraps across lines)
          Expanded(
            child: CustomText(
              text: v,
              size: 12.sp,
              color: valueColor ?? context.textBlackColor,
              weight: FontWeight.w600,
              letterSpacing: 0.3,
              overflow: TextOverflow.visible,
              maxLines: null, // allows wrapping
            ),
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

  Widget _buildPackageSelectorFromOffers({
    required BuildContext context,
    required List<OffersData> offers,
    required ValueNotifier<int?> selectedPackageIndex,
    required ValueNotifier<int> durationInHours,
    required ValueNotifier<double> selectedPrice,
    required TherapistsViewState therapistState,
  }) {
    // Map OffersData → view model safely
    final mapped = offers.map<_OfferVM>((o) {
      final cents = o.priceCents ?? 0;
      final price = cents / 100.0;
      return _OfferVM(
        title: o.title ?? '',
        subtitle: o.currency,
        minutes: o.durationMinutes ?? 60,
        price: price,
      );
    }).toList();

    if (mapped.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        addVerticalSpacing(8.h),
        ...List.generate(mapped.length, (index) {
          final pkg = mapped[index];
          final isSelected = selectedPackageIndex.value == index;

          return GestureDetector(
            onTap: () {
              selectedPackageIndex.value = index;
              durationInHours.value = (pkg.minutes / 60).ceil();
              selectedPrice.value = pkg.price;
            },
            child: Container(
              margin: EdgeInsets.only(bottom: 12.h),
              padding: EdgeInsets.symmetric(vertical: 8.h),
              decoration: BoxDecoration(
                color: isSelected
                    ? context.primaryColor.withValues(alpha: .05)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if ((pkg.subtitle ?? '').isNotEmpty) ...[
                        Text(
                          pkg.subtitle!,
                          style: GoogleFonts.lato(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: context.ashColor,
                          ),
                        ),
                        addVerticalSpacing(4.h),
                      ],
                      Text(
                        pkg.title ?? 'Free',
                        style: GoogleFonts.lato(
                          fontSize: 14.sp,
                          color: context.blackColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        "\$${((pkg.price) / 100).toStringAsFixed(2)}",
                        style: GoogleFonts.lato(
                          fontSize: 14.sp,
                          color: context.blackColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      addHorizontalSpacing(10.w),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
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

final _bullets = <String>[
  "How do I manage my emotions when they feel overwhelming?",
  "Why do I react so strongly in certain situations, and how can I change that?",
  "What are healthy ways to express anger, sadness, or frustration?",
  "How can I better understand what I’m feeling and why?",
  "What should I do when I feel numb, disconnected, or emotionally shut down?",
];

Widget _bullet(String text) => Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(text: "•  ", size: 14, color: HexColor("#7A7A7A")),
          Expanded(child: CustomText(text: text, size: 13)),
        ],
      ),
    );

// Purple promo card shown when there are no offers yet
class _SpecialOfferPromo extends StatelessWidget {
  final VoidCallback onTap;
  const _SpecialOfferPromo({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: HexColor("#E7D7FA"),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: "Got Special offers?",
            size: 15,
            weight: FontWeight.w700,
            color: context.blackColor,
          ),
          addVerticalSpacing(6),
          CustomText(
            text:
                "A curated collection of practical tools, resources, and guides designed to support your personal growth, emotional well-being, and mental clarity—anytime you need it.",
            size: 12,
          ),
          addVerticalSpacing(12),
          SwipeButton(
            text: "Add special offer",
            width: 1.sw,
            onClick: onTap,
          ),
        ],
      ),
    );
  }
}

class _OfferVM {
  final String? title;
  final String? subtitle; // "Chat" / "Video"
  final int minutes; // durationMinutes
  final double price; // priceCents/100

  _OfferVM({
    required this.title,
    required this.minutes,
    required this.price,
    this.subtitle,
  });
}
