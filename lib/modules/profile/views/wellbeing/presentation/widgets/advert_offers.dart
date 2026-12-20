import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/payment/domain/state/payment_type_enum.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/therapist_view_model.dart';

// Simple Offer model reference (optional, you can replace with yours)

class AddOfferSheet extends ConsumerStatefulWidget {
  final TherapistOffer? offer;

  const AddOfferSheet({
    super.key,
    this.offer,
  });

  @override
  ConsumerState<AddOfferSheet> createState() => _AddOfferSheetState();
}

class _AddOfferSheetState extends ConsumerState<AddOfferSheet> {
  final _titleCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();

  final _modes = const ['Chat', 'Video'];
  final _durations = const [15, 30, 45, 60, 90, 120, 180, 300];

  String? _mode;
  int? _duration;

  // bool get _valid {
  //   final t = _titleCtrl.text.trim();
  //   final p = double.tryParse(_priceCtrl.text.trim());
  //   return t.isNotEmpty &&
  //       _mode != null &&
  //       _duration != null &&
  //       p != null &&
  //       p > 0;
  // }

  bool get _valid {
    final t = _titleCtrl.text.trim();
    return t.isNotEmpty && _mode != null && _duration != null;
  }

  @override
  void initState() {
    super.initState();
    // Prefill if updating
    if (widget.offer != null) {
      _titleCtrl.text = widget.offer!.title;
      _priceCtrl.text = (widget.offer!.priceCents / 100).toStringAsFixed(2);
      _mode = widget.offer!.mode;
      _duration = widget.offer!.durationMinutes;
    }
  }

  @override
  Widget build(BuildContext context) {
    final vmNotiifer = ref.read(therapistsViewModelProvider.notifier);
    final vmState = ref.watch(therapistsViewModelProvider);
    final isUpdate = widget.offer != null;
    final isLoading = vmState.isCreatingOffer || vmState.isUpdatingOffer;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        10.w,
        10.h,
        10.w,
        5.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          addVerticalSpacing(AppSpacing.small),
          CustomText(
            text: isUpdate ? "Update offer" : "Add offers",
            size: 18.sp,
            weight: FontWeight.w800,
            color: context.blackColor,
          ),
          addVerticalSpacing(4),
          CustomText(
            text: isUpdate
                ? "Update your existing offer details."
                : "This will help you get more session bookings.",
            size: 12.sp,
            color: context.ashColor,
          ),
          addVerticalSpacing(AppSpacing.medium),
          CustomLabelTextField(
            labelText: "Offer title*",
            hintText: "Enter offer title",
            radius: 30.r,
            boxHPadding: 8,
            textCtrl: _titleCtrl,
          ),
          addVerticalSpacing(AppSpacing.medium),
          CustomLabelDropDown(
            labelText: "Select mode*",
            hintText: "Choose Chat or Video",
            items: _modes,
            selectedText: _mode,
            radius: 30.r,
            onChange: (v) => setState(() => _mode = v),
          ),
          addVerticalSpacing(AppSpacing.medium),
          CustomLabelDropDown(
            labelText: "Duration (minutes)*",
            hintText: "Select duration",
            items: _durations.map((d) => d.toString()).toList(),
            selectedText: _duration?.toString(),
            radius: 30.r,
            onChange: (v) => setState(() => _duration = int.tryParse(v ?? "")),
          ),
          addVerticalSpacing(AppSpacing.medium),
          CustomLabelTextField(
            labelText: "Consultation Amount (per session)*",
            hintText: "\$ 0.00",
            radius: 30.r,
            boxHPadding: 8,
            textCtrl: _priceCtrl,
            textInputForm: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
          ),
          addVerticalSpacing(AppSpacing.large),
          SwipeButton(
            text: isUpdate ? "Update offer" : "Add offer",
            width: 1.sw,
            loading: isLoading,
            onClick: _valid
                ? () async {
                    final priceText = _priceCtrl.text.trim();
                    final price = double.tryParse(priceText);
                    final body = {
                      "title": _titleCtrl.text.trim(),
                      "mode": _mode!,
                      "durationMinutes": _duration!,
                      if (price != null && price > 0) ...{
                        "priceCents":
                            (double.parse(_priceCtrl.text.trim()) * 100)
                                .toString(),
                        "currency": CurrencyEnum.usd.code,
                      }
                    };

                    if (isUpdate) {
                      await vmNotiifer.updateOffer(
                        therapistId: HiveStorage.userId.toString(),
                        body: body,
                      );
                    } else {
                      await vmNotiifer.createOffer(
                        therapistId: HiveStorage.userId.toString(),
                        body: body,
                      );
                    }

                    if (context.mounted) Navigator.of(context).maybePop();
                  }
                : null,
          ),
          addVerticalSpacing(AppSpacing.medium),
        ],
      ),
    );
  }
}

class TherapistOffer {
  final String title;
  final String mode;
  final int durationMinutes;
  final int priceCents;
  final String currency;

  TherapistOffer({
    required this.title,
    required this.mode,
    required this.durationMinutes,
    required this.priceCents,
    required this.currency,
  });
}
