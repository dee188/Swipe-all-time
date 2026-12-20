import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/views/widgets/onboarding_widgets_exporter.dart';

import 'models/geo_location_model.dart';
import 'models/location_service_state.dart';
import 'models/suggested_location_model.dart';
import 'provider/location_provider.dart';

class InputAddressBoxTwo extends StatefulHookConsumerWidget {
  final TextEditingController searchCtrl;
  final String? label;
  final String? hintText;
  final bool isReadOnly;
  final double? radius;
  final ValueChanged<String>? onChanged; // ✅ Added callback

  const InputAddressBoxTwo({
    super.key,
    required this.searchCtrl,
    this.label,
    this.radius,
    this.isReadOnly = false,
    this.hintText,
    this.onChanged,
  });

  @override
  InputAddressBoxState createState() => InputAddressBoxState();
}

class InputAddressBoxState extends ConsumerState<InputAddressBoxTwo> {
  @override
  Widget build(BuildContext context) {
    final LocationServiceState searchState =
        ref.watch(locationViewModelProvider);

    return Column(
      children: [
        if (widget.label == null)
          addVerticalSpacing(context.isSmallDevice ? 10 : AppSpacing.large),
        CustomLabelTextField(
          hintText: widget.hintText ?? "Enter address",
          labelText: widget.label,
          isReadOnly: widget.isReadOnly,
          radius: widget.radius,
          textCtrl: widget.searchCtrl,
          onChange: (val) {
            // ✅ Notify parent if provided
            if (widget.onChanged != null) {
              widget.onChanged!(val ?? "");
            }

            setState(() {});
            ref.read(locationViewModelProvider.notifier).searchLocations(
                  val ?? "",
                );
          },
        ),

        /// Loader when searching
        if (searchState.isSearching) ...[
          addVerticalSpacing(AppSpacing.medium),
          SizedBox(
            height: 150,
            child: RotatingImageLoader(
              size: 40,
              imagePath: AppImage.loader,
            ),
          ),
        ],

        /// Resolved address list
        if (!searchState.isSearching &&
            searchState.searchLocations?.isNotEmpty == true &&
            searchState.searchLocations?.firstOrNull?.formattedAddress != null)
          ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 15),
            physics: const NeverScrollableScrollPhysics(),
            itemCount: searchState.searchLocations!.length,
            separatorBuilder: (_, __) => const CustomDivider(),
            itemBuilder: (cxt, index) {
              final GeoLocationModel location =
                  searchState.searchLocations![index];
              return LocationItemBox(
                locationInfo: location,
                onTapped: () {
                  log.d(":::: Selected location ::: ${location.toJson()}");
                  widget.searchCtrl.text = location.formattedAddress!.trim();

                  // ✅ Notify parent after selection
                  if (widget.onChanged != null) {
                    widget.onChanged!(widget.searchCtrl.text);
                  }

                  ref.read(locationViewModelProvider.notifier).updateSelection(
                        isPrediction: false,
                        location: location,
                      );
                },
              );
            },
          ),

        /// Predictions (Google Places API suggestions)
        if (!searchState.isSearching &&
            searchState.predictions?.isNotEmpty == true)
          ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 15),
            physics: const NeverScrollableScrollPhysics(),
            itemCount: searchState.predictions!.length,
            separatorBuilder: (_, __) => const CustomDivider(),
            itemBuilder: (cxt, index) {
              final PredictionInfo prediction = searchState.predictions![index];
              return PredictionItemBox(
                predictionInfo: prediction,
                onTapped: () {
                  widget.searchCtrl.text = prediction.description!.trim();

                  // ✅ Notify parent after prediction selection
                  if (widget.onChanged != null) {
                    widget.onChanged!(widget.searchCtrl.text);
                  }

                  ref.read(locationViewModelProvider.notifier).updateSelection(
                        isPrediction: true,
                        predictionInfo: prediction,
                      );
                },
              );
            },
          ),
      ],
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/core/utils/core_utils_exporter.dart';
// import 'package:swipe/core/widget/core_widget_exporter.dart';
// import 'package:swipe/core/widget/spacer.dart';
// import 'package:swipe/cores/others/logger_service.dart';
// import 'package:swipe/modules/authentication/views/widgets/onboarding_widgets_exporter.dart';

// import 'models/geo_location_model.dart';
// import 'models/location_service_state.dart';
// import 'models/suggested_location_model.dart';
// import 'provider/location_provider.dart';

// class InputAddressBoxTwo extends StatefulHookConsumerWidget {
//   final TextEditingController searchCtrl;
//   final String? label;
//   final String? hintText;
//   final bool isReadOnly;
//   final double? radius;
//   const InputAddressBoxTwo({
//     super.key,
//     required this.searchCtrl,
//     this.label,
//     this.radius,
//     this.isReadOnly = false,
//     this.hintText,
//   });

//   @override
//   InputAddressBoxState createState() => InputAddressBoxState();
// }

// class InputAddressBoxState extends ConsumerState<InputAddressBoxTwo> {
//   @override
//   Widget build(BuildContext context) {
//     final LocationServiceState searchState =
//         ref.watch(locationViewModelProvider);
//     return Column(
//       children: [
//         if (widget.label == null)
//           addVerticalSpacing(context.isSmallDevice ? 10 : AppSpacing.large),
//         CustomLabelTextField(
//           hintText: widget.hintText ?? "Enter address",
//           labelText: widget.label,
//           isReadOnly: widget.isReadOnly,
//           radius: widget.radius,
//           textCtrl: widget.searchCtrl,
//           onChange: (val) {
//             setState(() {});
//             ref
//                 .read(
//                   locationViewModelProvider.notifier,
//                 )
//                 .searchLocations(
//                   val ?? "",
//                 );
//           },
//         ),
//         if (searchState.isSearching) ...[
//           addVerticalSpacing(AppSpacing.medium),
//           SizedBox(
//             height: 150,
//             child: RotatingImageLoader(
//               size: 40,
//               imagePath: AppImage.loader,
//             ),
//           ),
//         ],
//         if (!searchState.isSearching &&
//             searchState.searchLocations?.isEmpty == false &&
//             searchState.searchLocations?.firstOrNull?.formattedAddress !=
//                 null) ...[
//           ListView.separated(
//             shrinkWrap: true,
//             padding: EdgeInsets.symmetric(vertical: 15),
//             physics: const NeverScrollableScrollPhysics(),
//             itemBuilder: (cxt, index) {
//               final GeoLocationModel location =
//                   searchState.searchLocations![index];
//               return LocationItemBox(
//                 locationInfo: location,
//                 onTapped: () {
//                   log.d(
//                       "::::This is the selected location ::: ${location.toJson()}");
//                   widget.searchCtrl.text = location.formattedAddress!.trim();
//                   ref.read(locationViewModelProvider.notifier).updateSelection(
//                         isPrediction: false,
//                         location: location,
//                       );
//                 },
//               );
//             },
//             separatorBuilder: (_, __) {
//               return CustomDivider();
//             },
//             itemCount: searchState.predictions?.length ?? 0,
//           ),
//         ],
//         if (!searchState.isSearching &&
//             searchState.predictions?.isEmpty == false &&
//             searchState.predictions?.firstOrNull?.placeId != null) ...[
//           ListView.separated(
//             shrinkWrap: true,
//             padding: EdgeInsets.symmetric(vertical: 15),
//             physics: const NeverScrollableScrollPhysics(),
//             itemBuilder: (cxt, index) {
//               final PredictionInfo prediction = searchState.predictions![index];
//               return PredictionItemBox(
//                 predictionInfo: prediction,
//                 onTapped: () {
//                   widget.searchCtrl.text = prediction.description!.trim();
//                   ref
//                       .read(
//                         locationViewModelProvider.notifier,
//                       )
//                       .updateSelection(
//                         isPrediction: true,
//                         predictionInfo: prediction,
//                       );
//                 },
//               );
//             },
//             separatorBuilder: (_, __) {
//               return CustomDivider();
//             },
//             itemCount: searchState.predictions?.length ?? 0,
//           )
//         ]
//       ],
//     );
//   }
// }
