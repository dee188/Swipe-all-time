import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/events/data/event_view_model.dart';
import 'package:swipe/modules/events/data/model/event_model_res.dart'; // ✅ Import your EventInfo model
import 'package:swipe/modules/events/presentation/event_main/view_model/event_notifier.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/event_pass_info_box.dart';
import 'package:swipe/modules/payment/domain/payment_vm/payment_view_model.dart';
import 'package:swipe/modules/payment/domain/state/payment_type_enum.dart';

class EventPassView extends HookConsumerWidget {
  const EventPassView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentState = ref.watch(paymentViewModelProvider);
    final paymentNotifier = ref.read(paymentViewModelProvider.notifier);
    // final notifier = ref.read(eventsViewModelProvider.notifier);
    final state = ref.watch(eventsViewModelProvider);
    final EventInfo eventInfo = ref.read(eventLocalProvider).currentEventInfo!;
    final String formattedDate = eventInfo.date != null
        ? DateFormat("MMM dd, y").format(eventInfo.date!)
        : "N/A";
    final String eventTime = eventInfo.time ?? "--:--";

    final String eventTitle = eventInfo.title ?? "Untitled Event";
    final String eventAddress = eventInfo.address ?? "Unknown Location";
    final String useFullName = HiveStorage.fullName ?? "N/A";

    final userId = HiveStorage.userId.toString();
    // Is the user the event owner?
    final amOwner = (eventInfo.userId?.toString() ?? '') == userId;

    // Has the user already joined?
    final joined = state.members
        .any((m) => (m.userId?.toString() ?? m.id?.toString() ?? '') == userId);

    // Show attend button only if not owner & not already joined
    final showAttendCta = !amOwner && !joined;

    log.d(showAttendCta);

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        title: const AppBarTitleText(
          label: "Event Pass",
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(
          left: Constants.pageHorizontalPadding,
          right: Constants.pageHorizontalPadding,
          bottom: 20,
        ),
        child: SwipeButton(
          width: 200,
          text: "",
          loading:
              paymentState.isTriggeringPayment || paymentState.isStripePaying,
          onClick: () async {
            final isFree = eventInfo.amount == null ||
                eventInfo.amount!.isEmpty ||
                eventInfo.amount == "0";

            if (isFree) {
              // Free → Just go to download screen
              Get.toNamed(
                Routes.eventPassDownloadScreen,
                arguments: eventInfo,
              );
            } else {
              // Paid flow
              try {
                await paymentNotifier.initPaymentSheet(
                  type: PaymentType.events.value,
                  amount: eventInfo.amount!,
                  currency: eventInfo.currency ?? CurrencyEnum.usd.code,
                  merchantName: "Swipe Premium",
                  receiverId: eventInfo.userId ?? '',
                  productId: eventInfo.id ?? '',
                );

                Get.toNamed(
                  Routes.eventPassDownloadScreen,
                  arguments: eventInfo,
                );
              } catch (e) {
                ToastNotification.showSimpleNotification(
                  title: "❌ Payment failed: $e",
                );
              }
            }
          },
          child: CustomText(
            text: (eventInfo.amount == null ||
                    eventInfo.amount!.isEmpty ||
                    eventInfo.amount == "0")
                ? "Free"
                : "Pay ${formatMoney(
                    amount: eventInfo.amount!,
                    digitDecimal: 2,
                    currency: eventInfo.currency ?? '',
                  )}",
            color: context.whiteColor,
            weight: FontWeight.w600,
            size: 16.sp,
          ),
        ),
      ),
      body: SizedBox(
        height: context.deviceHeight,
        width: context.deviceWidth,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              addVerticalSpacing(AppSpacing.medium),
              Container(
                height: 586,
                width: 367.w,
                decoration: BoxDecoration(
                  color: context.whiteColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Center(
                        child: SwipeImageWidget(
                          imageUrl: eventInfo.image ?? '',
                          height: 186,
                          width: 339.w,
                          fit: BoxFit.cover,
                          usePlaceholder: true,
                        ),
                      ),
                    ),
                    addVerticalSpacing(AppSpacing.large),

                    /// ✅ Event Title
                    CustomText(
                      text: eventTitle,
                      weight: FontWeight.w600,
                      size: 16,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      fontFamily: "Lato",
                      color: context.blackColor,
                    ).paddingSymmetric(
                        horizontal: Constants.pageHorizontalPadding),
                    addVerticalSpacing(AppSpacing.medium),

                    /// ✅ Event & Attendee Info
                    Row(
                      children: [
                        Expanded(
                          child: EventPassInfoBox(
                            label: "Name",
                            value: useFullName,
                          ),
                        ),
                        Expanded(
                          child: EventPassInfoBox(
                            label: "Location",
                            value: eventAddress,
                          ),
                        ),
                      ],
                    ).paddingSymmetric(
                        horizontal: Constants.pageHorizontalPadding),
                    addVerticalSpacing(AppSpacing.small),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Expanded(
                          child: EventPassInfoBox(
                            label: "Date",
                            value: formattedDate,
                          ),
                        ),
                        Expanded(
                          child: EventPassInfoBox(
                            label: "Time",
                            value: eventTime,
                          ),
                        ),
                      ],
                    ).paddingSymmetric(
                        horizontal: Constants.pageHorizontalPadding),
                    addVerticalSpacing(AppSpacing.large),

                    /// ✅ Barcode / QR Section
                    Expanded(
                      child: Stack(
                        children: [
                          Container(
                            padding: EdgeInsets.only(top: 50.h),
                            height: 150,
                            child: HelperFunctions.drawBarcode(
                              eventInfo.id ?? "no-id",
                            ),
                          ),
                          DividerDesign(),
                        ],
                      ),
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
}
