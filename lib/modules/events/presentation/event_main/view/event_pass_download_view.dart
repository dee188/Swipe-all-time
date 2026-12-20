import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/events/data/model/event_model_res.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/events_widget_exporter.dart';

class EventPassDownloadView extends HookConsumerWidget {
  const EventPassDownloadView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ✅ Retrieve EventInfo passed as argument
    final args = Get.arguments;
    final EventInfo? eventInfo = args is EventInfo ? args : null;

    final String formattedDate = eventInfo?.date != null
        ? DateFormat("MMM dd, y").format(eventInfo!.date!)
        : "N/A";
    final String eventTime = eventInfo?.time ?? "--:--";
    final String eventTitle = eventInfo?.title ?? "Untitled Event";
    final String useFullName = HiveStorage.fullName ?? "N/A";

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomTextButton(
              text: "Cancel",
              textSize: 16,
              color: context.blackColor,
              weight: FontWeight.w700,
              fontFamily: "Lato",
              onClick: () => Get.back(),
            ),
            CustomTextButton(
              text: "Add",
              textSize: 16,
              color: context.blackColor,
              weight: FontWeight.w700,
              fontFamily: "Lato",
              onClick: () {
                // Here you can integrate with Apple Wallet / Google Wallet in the future
                Get.back();
              },
            ),
          ],
        ),
      ),
      body: SizedBox(
        height: context.deviceHeight,
        width: context.deviceWidth,
        child: SingleChildScrollView(
          child: Column(
            children: [
              addVerticalSpacing(AppSpacing.medium),
              Container(
                height: 513,
                width: 367.w,
                decoration: BoxDecoration(
                  color: context.whiteColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// ✅ Top banner section
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        color: context.primaryColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 16,
                        ),
                        height: 186,
                        width: 353.w,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Image.asset(
                              AppImage.appIconTwo,
                              height: 36,
                              width: 36,
                            ),
                            CustomText(
                              text: eventTitle,
                              weight: FontWeight.w600,
                              size: 24,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              fontFamily: "Lato",
                              color: Colors.white,
                            ),
                            CustomText(
                              text: useFullName,
                              weight: FontWeight.w500,
                              size: 16,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              fontFamily: "Lato",
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                    addVerticalSpacing(AppSpacing.large),

                    /// ✅ Date & Time Info
                    Row(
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

                    addVerticalSpacing(AppSpacing.medium),

                    /// ✅ Info Note
                    CustomText(
                      text:
                          "Note: ${eventInfo?.description ?? 'Ticket must be added to Apple Wallet to work.'}",
                      weight: FontWeight.w500,
                      maxLines: 2,
                      size: 13,
                      letterSpacing: -.3,
                      isCenter: true,
                      overflow: TextOverflow.ellipsis,
                      fontFamily: "Lato",
                      color: context.ashColor,
                    ).paddingSymmetric(
                        horizontal: Constants.pageHorizontalPadding),

                    /// ✅ Barcode section
                    Expanded(
                      child: Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.only(top: 50),
                            height: 150,
                            child: HelperFunctions.drawBarcode(
                              eventInfo?.id ?? "no-id",
                            ),
                          ),
                          DividerDesign(),
                        ],
                      ),
                    ),
                  ],
                ).paddingAll(Constants.pageHorizontalPadding),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
