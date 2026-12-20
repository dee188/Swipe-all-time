import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/onboarding_create_location_provider.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';

class EditableFullAddressSheet extends ConsumerWidget {
  final Map<String, dynamic> addressInfo;
  const EditableFullAddressSheet({
    super.key,
    required this.addressInfo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    log.d(":::This is the current address info::: $addressInfo");
    final controller = ref.read(textControllersProvider.notifier);

    return Column(
      children: [
        12.verticalSpace,
        Align(
          alignment: Alignment.topLeft,
          child: CustomText(
            text:
                "Please ensure that the information provided below are correct and fill any missing part.",
            size: HelperFunctions.isTabletDevice(context) ? 12 : 16,
            color: context.ashColor,
            isItalic: true,
          ),
        ),
        24.verticalSpace,
        CustomLabelTextField(
          hintText: "Address",
          labelText: "Address",
          textCtrl: controller.getTextController(
            TextControllerStrings.confirmAddress,
          ),
        ),
        12.verticalSpace,
        CustomLabelTextField(
          hintText: "city",
          labelText: "City",
          textCtrl: controller.getTextController(
            TextControllerStrings.confirmCity,
          ),
        ),
        12.verticalSpace,
        CustomLabelTextField(
          hintText: "country",
          labelText: "Country",
          textCtrl: controller.getTextController(
            TextControllerStrings.confirmCountry,
          ),
        ),
        12.verticalSpace,
        CustomLabelTextField(
          hintText: "postal code",
          labelText: "Postal Code",
          textCtrl: controller.getTextController(
            TextControllerStrings.confirmPostalCode,
          ),
        ),
        24.verticalSpace,
        SwipeButton(
          width: 200.w,
          text: "Continue",
          onClick: () {
            ref.read(locationProvider.notifier).completeLocation();
          },
        ),
        30.verticalSpace,
      ],
    );
  }
}
