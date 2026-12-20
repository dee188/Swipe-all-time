import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/assets_managment.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/utils/hex_color.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/loading_widget.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/reviews_view_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/state/therapist_state.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/therapist_view_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/discover_therapist_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_offer_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/widgets/booking_sheets_widget.dart';

class TherapistProfileView extends HookConsumerWidget {
  final DiscoverTherapistList therapist;
  const TherapistProfileView({
    super.key,
    required this.therapist,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsState = ref.watch(reviewsViewModelProvider);
    // final therapistState = ref.watch(therapistsViewModelProvider);
    final reviewsNotifier = ref.read(reviewsViewModelProvider.notifier);
    final notifier = ref.read(therapistsViewModelProvider.notifier);
    final tvmState = ref.watch(therapistsViewModelProvider);
    final List<OffersData> offers =
        tvmState.offersModelRes?.data ?? const <OffersData>[];
    final durationInHours = useState<int>(1);
    final selectedPackageIndex = useState<int?>(null);
    final selectedPrice = useState<double>(0.0);

    // // Grab detailed therapist data from API response
    // final TherapistData? therapistData =
    //     therapistState.therapistGetRes?.data?.isNotEmpty == true
    //         ? therapistState.therapistGetRes!.data!.first
    //         : null;

    // final sessions = therapistState.discoverTherapistRes?.data;

    final avatar = HelperFunctions.getFileUrl(
      fileId: therapist.avatarFileId ?? '',
      bucketId: ApiConstants.profileBucketId,
    );

    useEffect(() {
      Future.microtask(() async {
        if (therapist.id != null) {
          await reviewsNotifier.fetchReviews(therapistId: therapist.id!);
          // await notifier.getTherapistsData(therapistId: therapist.id!);
          notifier.getOffers(
            therapistId: therapist.id.toString(),
          );
          notifier.getConsultation(
            therapistId: therapist.id.toString(),
          );
        }
      });
      return null;
    }, [therapist.id]);
    final isOwnProfile = therapist.id == HiveStorage.userId;

    return Scaffold(
      backgroundColor: context.backgroundColor,
      resizeToAvoidBottomInset: false,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            addVerticalSpacing(50),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      Get.toNamed(Routes.dashboardScreen);
                    }
                  },
                  child: SizedBox(
                    height: 40.h,
                    width: 40.w,
                    child: Center(
                      child: SvgPicture.asset(
                        AppImage.mainBackIcon,
                      ),
                    ),
                  ),
                ),
                CustomText(
                  text: "Therapist Profile",
                  size: HelperFunctions.isTabletDevice(context) ? 20.sp : 24.sp,
                  weight: FontWeight.w600,
                  color: context.blackColor,
                  fontFamily: "Lato",
                ),
                SizedBox(width: 40.w),
              ],
            ),

            /// Therapist Image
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
            addVerticalSpacing(20),

            TherapistDetailsCard(
              name: therapist.fullName ?? '—',
              rate: (therapist.rateCentsPerHour ?? 0) / 100,
              specialty: therapist.specializations?.join(" | ") ?? "—",
              experience: "${therapist.yearsOfExperience} years",
              languages: therapist.languagesSpoken?.join(" | ") ?? "—",
              mode: therapist.sessionModes?.join(" | ") ?? "—",
              nextAvailable: therapist.nextAvailableLabel ?? "—",
            ),
            addVerticalSpacing(20),
            if (offers.isNotEmpty)
              _buildPackageSelectorFromOffers(
                context: context,
                offers: offers,
                tvmState: tvmState,
                selectedPackageIndex: selectedPackageIndex,
                durationInHours: durationInHours,
                selectedPrice: selectedPrice,
              ),

            /// Things you can ask me
            CustomText(
              text: "Things you can ask me:",
              size: 16.sp,
              weight: FontWeight.w700,
              color: context.textBlackColor,
            ),
            addVerticalSpacing(10),
            ..._questionList.map(
              (q) => Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: CustomText(
                  text: "~ $q",
                  size: 13.sp,
                  color: context.textBlackColor,
                ),
              ),
            ),

            addVerticalSpacing(20),

            /// Rating & View All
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
                    // Navigate to a "See All Reviews" screen if you have one
                    // Get.toNamed(Routes.reviewsScreen, arguments: therapist);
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
              Center(
                child: LoadingWidget(
                  color: context.primaryColor,
                ),
              )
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
            addVerticalSpacing(30),

            /// Book session button
            isOwnProfile
                ? GestureDetector(
                    onTap: () {
                      // Navigate to edit profile
                      Get.toNamed(
                        Routes.therapistProfessionSetup,
                        arguments: therapist,
                      );
                    },
                    child: Container(
                      width: 1.sw * .9,
                      height: 50.h,
                      decoration: BoxDecoration(
                        color: context.primaryColor,
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      alignment: Alignment.center,
                      child: CustomText(
                        text: "Edit Profile",
                        color: context.whiteColor,
                        size: 14.sp,
                        weight: FontWeight.w700,
                      ),
                    ),
                  )
                : GestureDetector(
                    onTap: () {
                      openBookingDisclaimerSheet(context, therapist);
                      // hydrate providers with therapist data before navigating
                      // final ref = ProviderScope.containerOf(context);

                      // // Personal
                      // ref.read(personalProfileProvider.notifier).update({
                      //   'fullName': therapist.fullName,
                      //   'dob': therapistData?.dateOfBirth,
                      //   'gender': '',
                      //   'address': therapistData?.residentialAddress,
                      //   'country': therapist.countryOfPractice,
                      //   'state': therapist.stateOfPractice,
                      // });

                      // // Professional
                      // ref.read(professionalInfoProvider.notifier).update({
                      //   'title': therapist.professionalTitle,
                      //   'years': therapistData?.yearsOfExperience,
                      //   'specialisations': therapist.specializations ?? [],
                      //   'languages': therapist.languagesSpoken ?? [],
                      //   'consultType': therapist.consultationType,
                      //   // 'availability': sessions?.availabilityWindow,
                      //   'rate': therapist.rateCentsPerHour == 0
                      //       ? null
                      //       : (therapist.rateCentsPerHour! / 100).toString(),
                      // });

                      // // Credentials
                      // ref.read(credentialsProvider.notifier).update({
                      //   'highestQual': therapistData?.highestQualification,
                      //   'licenseNumber': therapistData?.licenseCertNumber,
                      //   'issuingBody': therapistData?.issuingBody,
                      //   // NOTE: licenseFiles & identityFiles can’t be prefilled easily
                      // });

                      // // Approach
                      // ref.read(therapyApproachProvider.notifier).update({
                      //   'approaches': therapistData?.therapeuticApproach,
                      //   'prompt': therapistData?.clientPromptExamples,
                      //   'sessionModes':
                      //       sessions?.therapists?.first.sessionModes ?? [],
                      //   'crisisResponse':
                      //       therapistData?.acceptsEmergencyOrCrisis == true
                      //           ? "Yes"
                      //           : "No",
                      // });

                      // // 👇 Navigate into stepper
                      // Get.toNamed(
                      //   Routes.therapistProfileSetup,
                      //   arguments: therapist,
                      // );
                    },
                    child: Container(
                      width: 1.sw * .9,
                      height: 50.h,
                      decoration: BoxDecoration(
                        color: context.primaryColor,
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      alignment: Alignment.center,
                      child: CustomText(
                        text: "Book a session",
                        color: context.whiteColor,
                        size: 14.sp,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
            addVerticalSpacing(30),
          ],
        ),
      ),
    );
  }

  final List<String> _questionList = const [
    "How do I manage my emotions when they feel overwhelming?",
    "Why do I react so strongly in certain situations, and how can I change that?",
    "What are healthy ways to express anger, sadness, or frustration?",
    "How can I better understand what I’m feeling and why?",
    "What should I do when I feel numb, disconnected, or emotionally shut down?"
  ];

  Widget _buildPackageSelectorFromOffers({
    required BuildContext context,
    required List<OffersData> offers,
    required ValueNotifier<int?> selectedPackageIndex,
    required ValueNotifier<int> durationInHours,
    required ValueNotifier<double> selectedPrice,
    required TherapistsViewState tvmState,
  }) {
    // Map OffersData → view model safely
    final mapped = offers.map<_OfferVM>((o) {
      final cents = o.priceCents ?? 0;
      final price = cents / 100.0;

      return _OfferVM(
        title: o.title ?? '',
        subtitle: o.currency, // or o.mode if present in your upstream model
        minutes: o.durationMinutes ?? 60,
        price: price,
      );
    }).toList();

    if (mapped.isEmpty) return const SizedBox.shrink();

    return Skeletonizer(
      enabled: tvmState.isGettingOffers,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          addVerticalSpacing(AppSpacing.large),
          CustomText(
            text: "Special package",
            size: 14.sp,
            weight: FontWeight.w600,
          ),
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: CustomText(
                text: review,
                size: 13.sp,
                color: context.textBlackColor,
                maxLines: 4, // optional: prevents overflow
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(height: 4.h),
            CustomText(
              text: "$user · $timeAgo",
              size: 11.sp,
              color: context.ashColor,
            ),
          ],
        ),
      ),
    );
  }
}

class TherapistDetailsCard extends StatelessWidget {
  final String name;
  final double rate;
  final String specialty;
  final String experience;
  final String languages;
  final String mode;
  final String nextAvailable;

  const TherapistDetailsCard({
    super.key,
    required this.name,
    required this.rate,
    required this.specialty,
    required this.experience,
    required this.languages,
    required this.mode,
    required this.nextAvailable,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: context.whiteColor,
        border: Border.all(
          color: HexColor("#F1EAF5"),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Header row (name + price)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: GoogleFonts.lato(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: context.textBlackColor,
                ),
              ),
              Text(
                (rate == 0) ? 'Free' : "\$${rate.toStringAsFixed(2)}/hr",
                style: GoogleFonts.lato(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: context.textBlackColor,
                ),
              ),
            ],
          ),
          addVerticalSpacing(12),

          _buildInfoRow(context, "Specialty:", specialty),
          _divider(),
          _buildInfoRow(context, "Years of Experience :", experience),
          _divider(),
          _buildInfoRow(context, "Languages:", languages),
          _divider(),
          _buildInfoRow(context, "Session Mode:", mode),
          _divider(),
          _buildInfoRow(
            context,
            "Next Available:",
            nextAvailable,
            valueColor: HexColor("#A786BE"),
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
    bool isBold = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: GoogleFonts.lato(
                fontSize: 12.sp,
                color: context.ashColor,
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              style: GoogleFonts.lato(
                fontSize: 12.sp,
                color: valueColor ?? context.textBlackColor,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Divider(
      thickness: 0.5,
      height: 0,
      color: HexColor("#E5E5E5"),
    );
  }
}
