import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/cores/others/logger_service.dart';

import '../../../config/theme/app_theme.dart';
import '../../../modules/authentication/domain/view_model/notifier/phone_verify.dart';
import '../core_widget_exporter.dart';
import 'src/utils/phone_number.dart';
import 'src/utils/selector_config.dart';
import 'src/widgets/input_widget.dart';

class FormattedPhoneNumberBox extends ConsumerStatefulWidget {
  final bool isRequired;
  final Function(PhoneNumber number) onNumberChange;

  const FormattedPhoneNumberBox({
    super.key,
    this.isRequired = true,
    required this.onNumberChange,
  });

  @override
  ConsumerState<FormattedPhoneNumberBox> createState() =>
      _FormattedPhoneNumberBoxState();
}

String initialCountry = 'GB';
PhoneNumber number = PhoneNumber(isoCode: 'GB');

class _FormattedPhoneNumberBoxState
    extends ConsumerState<FormattedPhoneNumberBox> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InternationalPhoneNumberInput(
          onInputChanged: widget.onNumberChange,
          onInputValidated: (bool value) {},
          inputBorder: InputBorder.none,
          selectorConfig: const SelectorConfig(
            selectorType: PhoneInputSelectorType.dialog,
            setSelectorButtonAsPrefixIcon: true,
          ),
          ignoreBlank: false,
          hintText: "",
          autoValidateMode: AutovalidateMode.onUserInteraction,
          selectorTextStyle: TextStyle(
            color: context.blackColor,
            fontSize: 16.sp,
          ),
          initialValue: number,
          formatInput: true,
          keyboardType: const TextInputType.numberWithOptions(
            signed: true,
            decimal: true,
          ),
          onSaved: (PhoneNumber number) {
            log.d('On Saved: $number');
          },
        ),
        SizedBox(height: 5.h),
        if (!ref.watch(phoneVerificationProvider).isNumberVerified)
          Align(
            alignment: Alignment.centerLeft,
            child: CustomText(
              text: "Invalid phone number!",
              color: Colors.red,
              size: 13.sp,
              weight: FontWeight.w500,
            ),
          ),
      ],
    );
  }
}
