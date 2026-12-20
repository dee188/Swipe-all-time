import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/events/data/event_provider.dart';

import 'filter_settings_box.dart';

class SearchFilterBox extends HookConsumerWidget {
  const SearchFilterBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(serverEventsProvider.notifier);
    final eventState = ref.watch(serverEventsProvider);

    final selectedDistance =
        useState<double>(eventState.selectedDistance ?? 10);
    final startDate = useState<DateTime?>(eventState.selectedStartDate);
    final endDate = useState<DateTime?>(eventState.selectedEndDate);
    final pricingStatus = useState<String?>("Paid"); // Default selected

    void resetFilters() {
      selectedDistance.value = 10;
      startDate.value = null;
      endDate.value = null;
      pricingStatus.value = null;
      notifier.updateFilterParams({
        "distance": null,
        "startDate": null,
        "endDate": null,
      });
    }

    List<String> eventTypes = [
      "Free",
      "Paid",
    ];

    return Container(
      height: 1.sh * .65,
      padding: EdgeInsets.all(AppSpacing.medium),
      decoration: BoxDecoration(
        color: context.backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  text: "Filter by",
                  fontFamily: "Lato",
                  size: 18,
                  color: context.blackColor,
                  weight: FontWeight.w700,
                ),
                GestureDetector(
                  onTap: resetFilters,
                  child: CustomText(
                    text: "Clear",
                    color: context.primaryColor,
                    weight: FontWeight.w600,
                  ),
                )
              ],
            ),
            addVerticalSpacing(AppSpacing.medium),

            /// DISTANCE
            FilterDistanceSettings(
              initialValue: selectedDistance.value,
              onChanged: (val) => selectedDistance.value = val,
            ),

            addVerticalSpacing(AppSpacing.medium),

            /// DATE RANGE
            FilterDateSettings(
              initialStart: startDate.value,
              initialEnd: endDate.value,
              onDatePicked: (s, e) {
                startDate.value = s;
                endDate.value = e;
              },
            ),
            addVerticalSpacing(AppSpacing.medium),
            Divider(
              color: context.greyColor.withValues(alpha: .8),
            ),
            addVerticalSpacing(AppSpacing.medium),
            CustomLabelDropDown(
              labelText: "Pricing Status",
              hintText: "Pricing Status",
              items: eventTypes,
              radius: 30.r,
              selectedText: pricingStatus.value,
              onChange: (value) {
                pricingStatus.value = value;
              },
            ),
            const Spacer(),

            /// FOOTER BUTTONS
            Row(
              children: [
                Expanded(
                  child: SwipeButton(
                    text: "Reset all",
                    width: 1.sw,
                    textSize: 14.sp,
                    color: HexColor('#F1E4FA'),
                    textColor: context.textBlackColor,
                    onClick: resetFilters,
                  ),
                ),
                addHorizontalSpacing(AppSpacing.small),
                Expanded(
                  child: SwipeButton(
                    text: "Apply",
                    width: 1.sw,
                    textSize: 14.sp,
                    onClick: () {
                      notifier.updateFilterParams({
                        "distance": selectedDistance.value,
                        "startDate": startDate.value,
                        "endDate": endDate.value,
                      });
                      notifier.openFilterRoom(callClose: true);
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
