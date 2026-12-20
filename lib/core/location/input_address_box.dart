import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'provider/location_provider.dart';
import '../utils/core_utils_exporter.dart';
import '../widget/core_widget_exporter.dart';
import '../widget/spacer.dart';
import '../../modules/authentication/views/widgets/onboarding_widgets_exporter.dart';

import 'models/geo_location_model.dart';
import 'models/location_service_state.dart';
import 'models/suggested_location_model.dart';

import 'dart:async';

class InputAddressBox extends StatefulHookConsumerWidget {
  final TextEditingController searchCtrl;
  final String? label;
  final String? hintText;
  final Duration debounceTime;

  const InputAddressBox({
    super.key,
    required this.searchCtrl,
    this.label,
    this.hintText,
    this.debounceTime = const Duration(milliseconds: 500),
  });

  @override
  InputAddressBoxState createState() => InputAddressBoxState();
}

class InputAddressBoxState extends ConsumerState<InputAddressBox> {
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _debounceSearch(String? value) {
    if (_debounceTimer?.isActive ?? false) {
      _debounceTimer!.cancel();
    }

    _debounceTimer = Timer(widget.debounceTime, () {
      if (value != null && value.isNotEmpty) {
        ref.read(locationViewModelProvider.notifier).searchLocations(value);
      }
    });
  }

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
          textCtrl: widget.searchCtrl,
          onChange: (val) {
            setState(() {});
            _debounceSearch(val);
          },
        ),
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
        if (!searchState.isSearching &&
            searchState.searchLocations?.isEmpty == false &&
            searchState.searchLocations?.firstOrNull?.formattedAddress !=
                null) ...[
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(vertical: 15),
            itemBuilder: (cxt, index) {
              final GeoLocationModel location =
                  searchState.searchLocations![index];
              return LocationItemBox(
                locationInfo: location,
                onTapped: () {
                  widget.searchCtrl.text = location.formattedAddress!.trim();
                  ref
                      .read(
                        locationViewModelProvider.notifier,
                      )
                      .updateSelection(
                        isPrediction: false,
                        location: location,
                      );
                },
              );
            },
            separatorBuilder: (_, __) {
              return CustomDivider();
            },
            itemCount: searchState.searchLocations?.length ?? 0,
          ),
        ],
        if (!searchState.isSearching &&
            searchState.predictions?.isEmpty == false &&
            searchState.predictions?.firstOrNull?.placeId != null) ...[
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(vertical: 15),
            itemBuilder: (cxt, index) {
              final PredictionInfo prediction = searchState.predictions![index];
              return PredictionItemBox(
                predictionInfo: prediction,
                onTapped: () {
                  widget.searchCtrl.text = prediction.description!.trim();
                  ref
                      .read(
                        locationViewModelProvider.notifier,
                      )
                      .updateSelection(
                        isPrediction: true,
                        predictionInfo: prediction,
                      );
                },
              );
            },
            separatorBuilder: (_, __) {
              return CustomDivider();
            },
            itemCount: searchState.predictions?.length ?? 0,
          )
        ],
        24.verticalSpace,
      ],
    );
  }
}

///
///
///
// class InputAddressBox extends StatefulHookConsumerWidget {
//   final TextEditingController searchCtrl;
//   final String? label;
//   final String? hintText;
//   const InputAddressBox({
//     super.key,
//     required this.searchCtrl,
//     this.label,
//     this.hintText,
//   });

//   @override
//   InputAddressBoxState createState() => InputAddressBoxState();
// }

// class InputAddressBoxState extends ConsumerState<InputAddressBox> {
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
//             physics: const NeverScrollableScrollPhysics(),
//             padding: EdgeInsets.symmetric(vertical: 15),
//             itemBuilder: (cxt, index) {
//               final GeoLocationModel location =
//                   searchState.searchLocations![index];
//               return LocationItemBox(
//                 locationInfo: location,
//                 onTapped: () {
//                   widget.searchCtrl.text = location.formattedAddress!.trim();
//                   ref
//                       .read(
//                         locationViewModelProvider.notifier,
//                       )
//                       .updateSelection(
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
//         ],
//         24.verticalSpace,
//       ],
//     );
//   }
// }
