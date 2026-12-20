import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/assets_managment.dart';
import 'package:swipe/core/utils/constants/constants.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/utils/hex_color.dart';
import 'package:swipe/core/utils/money_formatter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/payment/domain/payment_vm/payment_view_model.dart';
import 'package:swipe/modules/payment/domain/state/payment_type_enum.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/state/therapist_state.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/therapist_view_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/discover_therapist_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_offer_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/widgets/booking_sheets_widget.dart';
import 'package:swipe/res/string_extension.dart';

class BookSessionPage extends HookConsumerWidget {
  final DiscoverTherapistList therapist;
  const BookSessionPage({
    super.key,
    required this.therapist,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stripeService = ref.read(paymentViewModelProvider.notifier);
    final notifier = ref.read(therapistsViewModelProvider.notifier);
    final tvmState = ref.watch(therapistsViewModelProvider);
    final List<OffersData> offers =
        tvmState.offersModelRes?.data ?? const <OffersData>[];
    final selectedMode = useState<String?>(
      (therapist.sessionModes?.isNotEmpty ?? false)
          ? therapist.sessionModes!.first
          : 'Online',
    );
    final durationInHours = useState<int>(1);
    final selectedPackageIndex = useState<int?>(null);
    final selectedPrice = useState<double>(0.0);
    final selectedDate = useState<DateTime?>(null);
    final selectedTimeSlot = useState<String?>(null);
    final maxHeight = MediaQuery.of(context).size.height * 0.9;

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifier.getOffers(
          therapistId: therapist.id.toString(),
        );
      });
      return null;
    }, []);

    ref.listen<TherapistsViewState>(
      therapistsViewModelProvider,
      (prev, next) async {
        // Only proceed when booking completes successfully
        final bookingRes = next.bookingRes?.data;
        if (bookingRes != null && prev?.bookingRes != next.bookingRes) {
          final price = selectedPrice.value;
          final bookingId = bookingRes.bookingId;

          if (price == 0) {
            Get.close(1);
          } else {
            notifier.uiHandler.therapyBooking(
              BookingPlanInfoBuilder(
                bookingName: 'Therapy Session',
                bookingPrice: price.toString(),
              ),
              price,
              'USD',
              bookingId ?? '', // productId
              therapist.id ?? '', // receiverId
              () async {
                try {
                  await stripeService.initPaymentSheet(
                    type: PaymentType.therapist.value,
                    amount: price.toString(),
                    currency: CurrencyEnum.usd.code,
                    merchantName: "Swipe Premium",
                    receiverId: therapist.id ?? '',
                    productId: bookingId ?? '',
                  );
                } catch (e) {
                  ToastNotification.showSimpleNotification(
                    title: "❌ Payment failed: $e",
                  );
                }
              },
            );
          }
        }
      },
    );

    return Scaffold(
      backgroundColor: context.backgroundColor,
      resizeToAvoidBottomInset: false,
      bottomNavigationBar: _buildBottomBar(
        context,
        ref,
        therapist,
        selectedMode,
        durationInHours,
        selectedPackageIndex,
        selectedPrice,
        selectedDate,
        selectedTimeSlot,
      ),
      body: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: ListView(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: SizedBox(
                      height: 40.h,
                      width: 40.w,
                      child: Center(
                        child: SvgPicture.asset(AppImage.mainBackIcon),
                      ),
                    ),
                  ),
                  CustomText(
                    text: "Book a session",
                    size:
                        HelperFunctions.isTabletDevice(context) ? 12.sp : 16.sp,
                    weight: FontWeight.w500,
                    color: context.blackColor,
                    fontFamily: "Lato",
                  ),
                  SizedBox(width: 40.w),
                ],
              ),
              addVerticalSpacing(AppSpacing.large),
              _buildTherapistCard(context, therapist),
              addVerticalSpacing(AppSpacing.large),
              _buildSessionTypeDropdown(context, therapist, selectedMode),
              addVerticalSpacing(AppSpacing.large),
              _buildDurationSelector(
                context,
                therapist,
                durationInHours,
                selectedPrice,
                selectedPackageIndex,
              ),
              if (offers.isNotEmpty)
                _buildPackageSelectorFromOffers(
                  context: context,
                  tvmState: tvmState,
                  offers: offers,
                  selectedPackageIndex: selectedPackageIndex,
                  durationInHours: durationInHours,
                  selectedPrice: selectedPrice,
                ),
              addVerticalSpacing(AppSpacing.large),
              _buildDatePicker(context, therapist, selectedDate),
              addVerticalSpacing(AppSpacing.medium),
              _buildTimeChips(context, therapist, selectedTimeSlot),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTherapistCard(BuildContext context, DiscoverTherapistList t) {
    final avatar = HelperFunctions.getFileUrl(
      fileId: t.avatarFileId ?? '',
      bucketId: ApiConstants.profileBucketId,
    );

    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: context.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .04),
            blurRadius: 6.r,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: SwipeImageWidget(
              imageUrl: avatar,
              fit: BoxFit.cover,
              usePlaceholder: true,
              allowFullScreen: true,
              height: 70.h,
              width: 60.w,
            ),
          ),
          addHorizontalSpacing(10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.fullName ?? "Therapist",
                  style: GoogleFonts.lato(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.sp,
                    color: context.blackColor,
                  ),
                ),
                addVerticalSpacing(4),
                _buildRatingStars(t.rating),
                addVerticalSpacing(4),
                RichText(
                  text: TextSpan(
                    style: GoogleFonts.lato(
                      fontSize: 12.sp,
                      color: context.ashColor,
                    ),
                    children: [
                      _infoSpan(
                        "Specialty: ",
                        t.specializations?.join(' | '),
                        context,
                      ),
                      _infoSpan(
                        "Languages: ",
                        t.languagesSpoken?.join(' | '),
                        context,
                      ),
                      _infoSpan(
                        "Session Mode: ",
                        t.sessionModes?.join(' | '),
                        context,
                      ),
                      _infoSpan(
                        "Next Available: ",
                        t.nextAvailableLabel,
                        context,
                        color: HexColor("#A786BE"),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  TextSpan _infoSpan(
    String label,
    String? value,
    BuildContext context, {
    Color? color,
  }) {
    return TextSpan(
      text: "$label${value ?? 'N/A'}\n",
      style: GoogleFonts.lato(
        fontSize: 10.sp,
        fontWeight: FontWeight.w400,
        color: color ?? context.textBlackColor,
      ),
    );
  }

  Widget _buildRatingStars(double? rating) {
    final r = rating?.floor() ?? 0;
    return Row(
      children: List.generate(
            r,
            (_) => Icon(
              Icons.star,
              color: Colors.orange,
              size: 12.sp,
            ),
          ) +
          List.generate(
            5 - r,
            (_) => Icon(
              Icons.star_border,
              color: Colors.orange,
              size: 12.sp,
            ),
          ),
    );
  }

  Widget _buildSessionTypeDropdown(
    BuildContext context,
    DiscoverTherapistList therapist,
    ValueNotifier<String?> selectedMode,
  ) {
    final modes = therapist.sessionModes ?? ["Online"];
    return CustomLabelDropDown(
      labelText: "Select session type",
      hintText: "Choose mode",
      items: modes,
      selectedText: selectedMode.value,
      radius: 30.r,
      onChange: (val) => selectedMode.value = val,
    );
  }

  Widget _buildDurationSelector(
    BuildContext context,
    DiscoverTherapistList therapist,
    ValueNotifier<int> durationInHours,
    ValueNotifier<double> selectedPrice,
    ValueNotifier<int?> selectedPackageIndex,
  ) {
    final baseRate = (therapist.rateCentsPerHour ?? 0) / 100.0;

    // If no package is selected, show baseRate × hours
    final priceToShow = (selectedPackageIndex.value != null)
        ? selectedPrice.value
        : baseRate * durationInHours.value;

    // Keep selectedPrice in sync for manual flow
    if (selectedPackageIndex.value == null) {
      selectedPrice.value = priceToShow;
    }

    void updateManualDuration(int change) {
      // Deselect any selected package
      if (selectedPackageIndex.value != null) {
        selectedPackageIndex.value = null;
        selectedPrice.value = 0.0;
      }

      final newValue = durationInHours.value + change;
      if (newValue > 0) {
        durationInHours.value = newValue;

        // Recompute manual price after change
        selectedPrice.value = baseRate * durationInHours.value;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomText(
              text: "Adjust session duration",
              size: 14.sp,
              fontFamily: "Lato",
              weight: FontWeight.w600,
            ),
            Text(
              (priceToShow == 0)
                  ? 'Free'
                  // : "@ \$${(priceToShow / 100).toStringAsFixed(2)}",
                  : "@ \$${priceToShow.toStringAsFixed(2)}",
              style: GoogleFonts.lato(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: context.blackColor,
              ),
            ),
          ],
        ),
        addVerticalSpacing(8.h),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30.r),
            border: Border.all(
              width: .5.w,
              color: context.ashColor.withValues(alpha: .3),
            ),
          ),
          child: Row(
            children: [
              _durationButton(context, Icons.remove, () {
                updateManualDuration(-1);
              }, left: true),
              _durationDivider(context),
              Expanded(
                child: Center(
                  child: Text(
                    "${durationInHours.value} hr",
                    style: GoogleFonts.lato(
                      fontSize: 16.sp,
                      color: context.blackColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              _durationDivider(context),
              _durationButton(context, Icons.add, () {
                updateManualDuration(1);
              }, right: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _durationDivider(BuildContext context) => Container(
        width: 1,
        height: 40.h,
        color: context.ashColor.withValues(alpha: .3),
      );

  Widget _durationButton(
    BuildContext context,
    IconData icon,
    VoidCallback onTap, {
    bool left = false,
    bool right = false,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.horizontal(
          left: left ? const Radius.circular(30) : Radius.zero,
          right: right ? const Radius.circular(30) : Radius.zero,
        ),
        child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(vertical: 12.h),
          child: Icon(
            icon,
            color: context.primaryColor,
            size: 18.sp,
          ),
        ),
      ),
    );
  }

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
                          // "\$${((pkg.price) / 100).toStringAsFixed(2)}",
                          "\$${pkg.price.toStringAsFixed(2)}",
                          style: GoogleFonts.lato(
                            fontSize: 14.sp,
                            color: context.blackColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        addHorizontalSpacing(10.w),
                        _buildCustomRadio(isSelected, context),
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

  Widget _buildCustomRadio(bool isSelected, BuildContext context) {
    return Container(
      width: 22.w,
      height: 22.h,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: HexColor('#BC97D6'),
          width: 1.w,
        ),
      ),
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: isSelected ? 10.w : 0,
          height: isSelected ? 10.h : 0,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isSelected ? HexColor('#BC97D6') : Colors.transparent,
          ),
        ),
      ),
    );
  }

  // Widget _buildDatePicker(
  //   BuildContext context,
  //   ValueNotifier<DateTime?> selectedDate,
  // ) {
  //   return CustomLabelTextField(
  //     labelText: "Select Date",
  //     hintText: "DD/MM/YYYY",
  //     isRequired: true,
  //     radius: 30.r,
  //     boxHPadding: 12,
  //     isReadOnly: true,
  //     suffixIcon: GestureDetector(
  //       onTap: () async {
  //         final picked = await showDatePicker(
  //           context: context,
  //           firstDate: DateTime.now(),
  //           lastDate: DateTime.now().add(const Duration(days: 365)),
  //           initialDate: DateTime.now(),
  //           initialEntryMode: DatePickerEntryMode.calendarOnly,
  //         );
  //         if (picked != null) selectedDate.value = picked;
  //       },
  //       child: SvgPicture.asset(AppImage.pickedDate, height: 40.h, width: 40.w),
  //     ),
  //     textCtrl: TextEditingController(
  //       text: selectedDate.value != null
  //           ? DateFormat('dd/MM/yyyy').format(selectedDate.value!)
  //           : '',
  //     ),
  //   );
  // }

  Widget _buildDatePicker(
    BuildContext context,
    DiscoverTherapistList therapist,
    ValueNotifier<DateTime?> selectedDate,
  ) {
    final nextAvailable = therapist.nextAvailableUtc?.toLocal();

    // Define the first selectable date
    final firstDate = nextAvailable ?? DateTime.now();

    // Generate weekly date options from next available
    final weeklyDates = List.generate(6, (i) {
      return firstDate.add(Duration(days: i * 7));
    });

    return CustomLabelDropDown(
      labelText: "Select Date",
      hintText: "Choose a session date",
      radius: 30.r,
      items: weeklyDates
          .map((d) => DateFormat('EEE, MMM d, yyyy').format(d))
          .toList(),
      selectedText: selectedDate.value != null
          ? DateFormat('EEE, MMM d, yyyy').format(selectedDate.value!)
          : null,
      onChange: (val) {
        final picked = weeklyDates.firstWhere(
          (d) => DateFormat('EEE, MMM d, yyyy').format(d) == val,
        );
        selectedDate.value = picked;
      },
    );
  }

  // Widget _buildTimeChips(
  //   BuildContext context,
  //   ValueNotifier<String?> selectedTimeSlot,
  // ) {
  //   final timeSlots = ["9:00am", "10:00am", "11:00am", "12:00pm", "01:00pm"];
  //   return Wrap(
  //     spacing: 12.w,
  //     runSpacing: 12.h,
  //     children: timeSlots.map((slot) {
  //       final selected = selectedTimeSlot.value == slot;
  //       return GestureDetector(
  //         onTap: () => selectedTimeSlot.value = slot,
  //         child: Container(
  //           padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
  //           decoration: BoxDecoration(
  //             color: HexColor('#F8F2FC'),
  //             borderRadius: BorderRadius.circular(8.r),
  //             border: Border.all(
  //               width: 1,
  //               color: selected ? context.primaryColor : HexColor('#E6D7F7'),
  //             ),
  //           ),
  //           child: Text(
  //             slot,
  //             style: TextStyle(
  //                 fontSize: 14.sp,
  //                 fontWeight: FontWeight.w500,
  //                 color: context.blackColor),
  //           ),
  //         ),
  //       );
  //     }).toList(),
  //   );
  // }

  Widget _buildTimeChips(
    BuildContext context,
    DiscoverTherapistList therapist,
    ValueNotifier<String?> selectedTimeSlot,
  ) {
    // If therapist has a next available UTC time, build times around it
    List<String> timeSlots = [];

    if (therapist.nextAvailableUtc != null) {
      final baseTime = therapist.nextAvailableUtc!.toLocal();
      final formatter = DateFormat('h:mma'); // e.g. "12:00PM"

      // Generate nearby slots: -1h, +0h, +1h, +2h
      for (int offset = -1; offset <= 2; offset++) {
        final time = baseTime.add(Duration(hours: offset));
        if (time.isAfter(DateTime.now())) {
          timeSlots.add(formatter.format(time));
        }
      }

      // Ensure we don't have duplicates and keep sorted order
      timeSlots = timeSlots.toSet().toList()..sort();
    } else {
      // Fallback static slots
      timeSlots = ["9:00AM", "10:00AM", "11:00AM", "12:00PM", "1:00PM"];
    }

    return Wrap(
      spacing: 12.w,
      runSpacing: 12.h,
      children: timeSlots.map((slot) {
        final selected = selectedTimeSlot.value == slot;
        return GestureDetector(
          onTap: () => selectedTimeSlot.value = slot,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: selected ? HexColor('#E6D7F7') : HexColor('#F8F2FC'),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                width: 1,
                color: selected ? context.primaryColor : HexColor('#E6D7F7'),
              ),
            ),
            child: Text(
              slot,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: context.blackColor,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    WidgetRef ref,
    DiscoverTherapistList therapist,
    ValueNotifier<String?> selectedMode,
    ValueNotifier<int> durationInHours,
    ValueNotifier<int?> selectedPackageIndex,
    ValueNotifier<double> selectedPrice,
    ValueNotifier<DateTime?> selectedDate,
    ValueNotifier<String?> selectedTimeSlot,
  ) {
    final state = ref.watch(therapistsViewModelProvider);
    final notifier = ref.read(therapistsViewModelProvider.notifier);

    final double baseRate = (therapist.rateCentsPerHour ?? 0) / 100.0;

    // User must at least pick mode, date & time
    final bool hasCoreSelections = selectedMode.value != null &&
        selectedDate.value != null &&
        selectedTimeSlot.value != null;

    // ✅ Now: package is optional
    final bool readyToProceed = hasCoreSelections;

    return Container(
      color: context.backgroundColor,
      padding: EdgeInsets.fromLTRB(
        Constants.pageHorizontalPadding,
        10.h,
        Constants.pageHorizontalPadding,
        10.h,
      ),
      child: SwipeButton(
        text: "Proceed",
        width: 1.sw,
        onClick: readyToProceed
            ? () {
                try {
                  final formattedDate =
                      DateFormat('dd/MM/yyyy').format(selectedDate.value!);

                  // Build start datetime
                  final date = selectedDate.value!;
                  final timeLabel = selectedTimeSlot.value!;
                  final normalized = timeLabel.normalizeTime.trim();

                  // Use explicit pattern and locale to avoid failures in release mode/different locales
                  final timeDateFormat = DateFormat("h:mm a", "en_US");
                  final timeParts = timeDateFormat.parse(normalized);

                  final startDateTime = DateTime(
                    date.year,
                    date.month,
                    date.day,
                    timeParts.hour,
                    timeParts.minute,
                  );

                  final startAt =
                      DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(startDateTime);

                  // Compute duration and price
                  int durationMinutes = durationInHours.value * 60;
                  String? offerId;
                  double price;

                  if (selectedPackageIndex.value != null) {
                    // Use selected offer
                    offerId = state
                        .offersModelRes?.data?[selectedPackageIndex.value!].id;
                    price = selectedPrice.value;
                  } else {
                    // Fallback manual price
                    price = baseRate * durationInHours.value;
                  }

                  final body = {
                    "\$id": therapist.id,
                    if (offerId != null) "offerId": offerId,
                    "mode": selectedMode.value ?? "Video",
                    "startAt": startAt,
                    "durationMinutes": durationMinutes,
                    "currency": CurrencyEnum.usd.code,
                    "priceCents": (price * 100).toInt(),
                  };

                  showModalBottomSheet(
                    context: context,
                    useRootNavigator: true,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(25.r)),
                    ),
                    builder: (context) => FractionallySizedBox(
                      heightFactor: 0.5,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                        child: BookingSummarySheet(
                          mode: selectedMode.value!,
                          date: formattedDate,
                          time: selectedTimeSlot.value!,
                          price: price,
                          onPay: () {
                            Navigator.pop(context);
                            notifier.bookTherapist(
                              body: body,
                              therapistId: therapist.id.toString(),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                } catch (e) {
                  ToastNotification.showSimpleNotification(
                    title: "Error processing booking: $e",
                  );
                }
              }
            : null,
      ),
    );
  }
  // Widget _buildBottomBar(
  //   BuildContext context,
  //   WidgetRef ref,
  //   Therapist therapist,
  //   ValueNotifier<String?> selectedMode,
  //   ValueNotifier<int> durationInHours,
  //   ValueNotifier<int?> selectedPackageIndex,
  //   ValueNotifier<double> selectedPrice,
  //   ValueNotifier<DateTime?> selectedDate,
  //   ValueNotifier<String?> selectedTimeSlot,
  // ) {
  //   final state = ref.watch(therapistsViewModelProvider);
  //   final notifier = ref.read(therapistsViewModelProvider.notifier);
  //   final readyToProceed = selectedMode.value != null &&
  //       selectedPackageIndex.value != null &&
  //       selectedDate.value != null &&
  //       selectedTimeSlot.value != null;

  //   return Container(
  //     color: context.backgroundColor,
  //     padding: EdgeInsets.fromLTRB(
  //       Constants.pageHorizontalPadding,
  //       10.h,
  //       Constants.pageHorizontalPadding,
  //       10.h,
  //     ),
  //     child: SwipeButton(
  //       text: "Proceed",
  //       width: 1.sw,
  //       onClick: readyToProceed
  //           ? () {
  //               final formattedDate =
  //                   DateFormat('dd/MM/yyyy').format(selectedDate.value!);
  //               final price = selectedPrice.value;

  //               // 1. Combine selected date + time into DateTime
  //               final date = selectedDate.value!;
  //               final timeLabel = selectedTimeSlot.value!;
  //               final timeParts =
  //                   DateFormat.jm().parse(timeLabel); // e.g. "9:00am"
  //               final startDateTime = DateTime(
  //                 date.year,
  //                 date.month,
  //                 date.day,
  //                 timeParts.hour,
  //                 timeParts.minute,
  //               );

  //               // Format ISO-8601
  //               final startAt =
  //                   DateFormat("yyyy-MM-ddTHH:mm:ss").format(startDateTime);

  //               // 2. Figure out session duration
  //               int durationMinutes;
  //               String? offerId;

  //               if (selectedPackageIndex.value != null) {
  //                 // A package is chosen → pull hours & convert
  //                 final pkgHours = durationInHours.value;
  //                 durationMinutes = pkgHours * 60;
  //                 offerId = state
  //                     .offersModelRes?.data?[selectedPackageIndex.value!].id;
  //               } else {
  //                 // Manual selection
  //                 durationMinutes = durationInHours.value * 60;
  //               }

  //               // 3. Prepare body
  //               final body = {
  //                 if (offerId != null) "offerId": offerId,
  //                 "mode": selectedMode.value ?? "Video",
  //                 "startAt": startAt,
  //                 "durationMinutes": durationMinutes,
  //                 "currency": CurrencyEnum.usd.code,
  //                 "priceCents": (selectedPrice.value * 100).toInt(),
  //               };

  //               showModalBottomSheet(
  //                 context: context,
  //                 useRootNavigator: true,
  //                 isScrollControlled: true,
  //                 backgroundColor: Colors.transparent,
  //                 shape: RoundedRectangleBorder(
  //                   borderRadius: BorderRadius.vertical(
  //                     top: Radius.circular(25.r),
  //                   ),
  //                 ),
  //                 builder: (context) => FractionallySizedBox(
  //                   heightFactor: 0.5,
  //                   child: ClipRRect(
  //                     borderRadius: const BorderRadius.vertical(
  //                       top: Radius.circular(20),
  //                     ),
  //                     child: BookingSummarySheet(
  //                       mode: selectedMode.value!,
  //                       date: formattedDate,
  //                       time: selectedTimeSlot.value!,
  //                       price: price,
  //                       onPay: () {
  //                         Navigator.pop(context);
  //                         // final body = {
  //                         //   "offerId": "68dd79e3000c0a425afe", //optional
  //                         //   "mode": "Video", // 'Chat','Video'
  //                         //   "startAt": "2025-10-01T20:02:00",
  //                         //   "endAt":
  //                         //       "", //optional; ignored when offerId is provided
  //                         //   "durationMinutes":
  //                         //       60 //optional; ignored when offerId is provided
  //                         // };
  //                         notifier.bookTherapist(body: body).then((_) {
  //                           notifier.uiHandler.therapyBooking(
  //                             BookingPlanInfoBuilder(
  //                               bookingName: 'Therapy Session',
  //                               bookingPrice: price.toString(),
  //                             ),
  //                             double.parse(price.toString()),
  //                             'USD',
  //                             () async {
  //                               try {
  //                                 final stripeService =
  //                                     ref.read(stripePaymentProvider);

  //                                 /// Initialize PaymentSheet with ApplePay/GooglePay
  //                                 await stripeService.initPaymentSheet(
  //                                   type: PaymentType.therapist.value,
  //                                   amount: price.toString(),
  //                                   currency: 'USD',
  //                                   merchantName: "Swipe Premium",
  //                                   receiverId: therapist.id ?? '',
  //                                   productId: therapist.id ?? '',
  //                                 );

  //                                 /// Show the payment sheet (user can pick ApplePay, GooglePay or Card)
  //                                 await stripeService.presentPaymentSheet();
  //                                 Get.back();
  //                               } catch (e) {
  //                                 ToastNotification.showSimpleNotification(
  //                                   title: "❌ Payment failed: $e",
  //                                 );
  //                               }
  //                             },
  //                           );
  //                         });
  //                       },
  //                     ),
  //                   ),
  //                 ),
  //               );
  //             }
  //           : null,
  //     ),
  //   );
  // }
}

class BookingPlanInfoBuilder extends ConsumerWidget {
  final String bookingName;
  final String bookingPrice;

  const BookingPlanInfoBuilder({
    super.key,
    required this.bookingName,
    required this.bookingPrice,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15.w),
      height: 90,
      width: 1.sw,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.66),
        color: context.whiteColor,
      ),
      child: Row(
        children: [
          Image.asset(
            AppImage.handLogo2,
            height: 45.h,
          ),
          addHorizontalSpacing(AppSpacing.small),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomText(
                  text: bookingName,
                  size: 15.1,
                  weight: FontWeight.w600,
                  color: context.blackColor,
                  fontFamily: "Lato",
                ),
                CustomText(
                  text: "Swipe: Dating • ${formatMoney(
                    amount: (double.parse(bookingPrice) / 100).toString(),
                    digitDecimal: 2,
                  )}",
                  size: 12.sp,
                  color: context.textSecondaryColor.withValues(alpha: 0.6),
                  fontFamily: "Lato",
                ),
              ],
            ),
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

class SessionPackage {
  final String label;
  final String? subtitle;
  final int hours;
  final double price;

  SessionPackage({
    required this.label,
    required this.hours,
    required this.price,
    this.subtitle,
  });
}
