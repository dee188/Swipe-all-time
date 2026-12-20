import 'package:flutter/material.dart';

import '../../../../core/location/models/location_model_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';

class PredictionItemBox extends StatelessWidget {
  final PredictionInfo predictionInfo;
  final Function() onTapped;
  const PredictionItemBox({
    super.key,
    required this.predictionInfo,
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
          text: "${predictionInfo.description}",
          isItalic: true,
          fontFamily: "Lato",
        ),
      ),
    );
  }
}
