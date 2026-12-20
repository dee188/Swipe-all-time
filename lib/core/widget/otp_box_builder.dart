import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:pinput/pinput.dart';

import '../../config/theme/app_theme.dart';
import '../../modules/authentication/domain/view_model/notifier/text_controllers.dart';
import '../local_data/text_controller_constants.dart';
import 'core_widget_exporter.dart';
import 'spacer.dart';

class OtpBoxBuilder extends StatefulHookConsumerWidget {
  final ValueChanged<String?>? onChanged;
  final int pinCount;

  const OtpBoxBuilder({
    super.key,
    this.onChanged,
    this.pinCount = 6,
  });

  @override
  ConsumerState<OtpBoxBuilder> createState() => _OtpBoxBuilderState();
}

class _OtpBoxBuilderState extends ConsumerState<OtpBoxBuilder> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveFillColor = (context.isDarkMode
        ? context.fieldColor.withValues(alpha: .6)
        : context.whiteColor);
    final Color focusedBorderColor = context.secondaryColor;
    final otpController = ref
        .read(
          textControllersProvider.notifier,
        )
        .getTextController(
          TextControllerStrings.otpCode,
        );

    final PinTheme defaultPinTheme = PinTheme(
      width: 50.w,
      height: 50.h,
      textStyle: GoogleFonts.lato(
        fontSize: 16.sp,
        fontWeight: FontWeight.w700,
        color: context.blackColor,
      ),
      decoration: BoxDecoration(
        color: effectiveFillColor,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: context.borderColor),
      ),
    );

    final PinTheme focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: focusedBorderColor),
      ),
    );

    final PinTheme submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        color: effectiveFillColor,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: focusedBorderColor),
      ),
    );

    final PinTheme errorPinTheme = defaultPinTheme.copyBorderWith(
      border: Border.all(color: Colors.redAccent),
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Pinput(
        length: widget.pinCount,
        separatorBuilder: (index) => addHorizontalSpacing(15),
        defaultPinTheme: defaultPinTheme,
        focusedPinTheme: focusedPinTheme,
        submittedPinTheme: submittedPinTheme,
        errorPinTheme: errorPinTheme,
        controller: otpController,
        mainAxisAlignment: MainAxisAlignment.start,
        onChanged: widget.onChanged,
        obscureText: false,
        obscuringCharacter: "•",
        focusNode: _focusNode,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        cursor: CustomText(
          text: '|',
          size: 20.sp,
          color: focusedBorderColor,
        ),
        isCursorAnimationEnabled: true,
        showCursor: true,
      ),
    );
  }
}
