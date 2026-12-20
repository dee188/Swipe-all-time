import 'package:flutter/material.dart';
import 'package:swipe/core/utils/helper_functions.dart';

import '../../../../core/location/models/location_model_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';

class LocationItemBox extends StatelessWidget {
  final GeoLocationModel locationInfo;
  final Function() onTapped;
  const LocationItemBox({
    super.key,
    required this.locationInfo,
    required this.onTapped,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTapped,
      child: Container(
        height: 50,
        color: Colors.transparent,
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 15),
        alignment: Alignment.centerLeft,
        child: CustomText(
          text: "${locationInfo.formattedAddress}",
          isItalic: true,
          fontFamily: "Lato",
          size: HelperFunctions.isTabletDevice(context) ? 10 : 16,
        ),
      ),
    );
  }
}
