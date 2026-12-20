// TherapistProfessionSetup — design-polished

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/view_model/welbeing_notifier.dart';

class TherapistProfessionSetup extends StatefulHookConsumerWidget {
  const TherapistProfessionSetup({super.key});

  @override
  ConsumerState<TherapistProfessionSetup> createState() =>
      _TherapistProfessionSetupState();
}

class _TherapistProfessionSetupState
    extends ConsumerState<TherapistProfessionSetup> {
  // Options (hydrate via API later if needed)
  final List<String> specOptions = const [
    'Anxiety',
    'Trauma',
    'Relationships',
    'Addiction',
    'Break up',
    'Grief',
  ];
  final langOptions = const [
    'English',
    'Arabic',
    'French',
    'Spanish',
    'Hindi',
    'German',
    'Chinese',
    'Dutch',
    'Croatian',
    'Catalan',
  ];
  final consultTypes = const ['Paid', 'Free'];

  final currencyTypes = const [
    "USD (\$)",
    "GBP (£)",
    "EUR (€)",
    "CAD (C\$)",
    "AUD (A\$)",
  ];

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(professionalInfoProvider);
    final vm = ref.read(professionalInfoProvider.notifier);

    final titleCtrl = useTextEditingController(text: st.title ?? '');
    final yearsCtrl =
        useTextEditingController(text: st.years == null ? '' : '${st.years}');
    final rateCtrl = useTextEditingController(text: st.rate ?? '');

    useEffect(() {
      void sync() => vm.update({
            'title':
                titleCtrl.text.trim().isEmpty ? null : titleCtrl.text.trim()
          });
      titleCtrl.addListener(sync);
      return () => titleCtrl.removeListener(sync);
    }, [titleCtrl]);

    bool isValid() {
      final titleOk = (st.title?.trim().isNotEmpty ?? false);
      final expOk = (st.years != null && st.years! > 0);
      final specsOk = st.specialisations.isNotEmpty;
      final langsOk = st.languages.isNotEmpty;

      final consultType = st.consultType?.trim();
      final consultOk = consultType != null && consultType.isNotEmpty;

      final isPaid = consultType?.toLowerCase() == 'paid';

      final currencyOk = isPaid ? (st.currency?.isNotEmpty ?? false) : true;
      final rateOk = isPaid ? (st.rate?.trim().isNotEmpty ?? false) : true;

      return titleOk &&
          expOk &&
          specsOk &&
          langsOk &&
          consultOk &&
          currencyOk &&
          rateOk;
    }

    String? firstMissingField() {
      if (st.title?.trim().isNotEmpty != true) {
        return "Please enter your professional title.";
      }

      if (st.specialisations.isEmpty) {
        return "Please select at least one area of specialisation.";
      }

      if (st.years == null || st.years == 0) {
        return "Please enter your years of experience.";
      }

      if (st.languages.isEmpty) {
        return "Please select at least one language.";
      }

      if (st.consultType?.isNotEmpty != true) {
        return "Please select a consultation type.";
      }

      if (st.consultType == 'Paid') {
        if (st.currency?.isNotEmpty != true) {
          return "Please select a currency for paid sessions.";
        }
        if (st.rate?.trim().isNotEmpty != true) {
          return "Please enter your consultation rate.";
        }
      }

      return null;
    }

    return Scaffold(
      backgroundColor: context.backgroundColor,
      resizeToAvoidBottomInset: true,
      bottomNavigationBar: Container(
        color: context.backgroundColor,
        padding: EdgeInsets.fromLTRB(
          Constants.pageHorizontalPadding,
          10.h,
          Constants.pageHorizontalPadding,
          20.h,
        ),
        child: SwipeButton(
          text: "Continue",
          width: 1.sw,
          onClick: isValid() && !st.submitting
              ? () {
                  Get.toNamed(Routes.therapistCredentials);
                }
              : () {
                  final msg = firstMissingField() ??
                      "Please complete all required fields before continuing.";
                  ToastNotification.showSimpleNotification(title: msg);
                },
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
          vertical: 40.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            addVerticalSpacing(AppSpacing.xLarge),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Get.back(),
                  child: SizedBox(
                    height: 40.h,
                    width: 40.w,
                    child: Center(
                      child: SvgPicture.asset(
                        AppImage.mainBackIcon,
                      ),
                    ),
                  ),
                ),
                CustomText(
                  text: "2 of 4",
                  size: 16.sp,
                  color: context.ashColor,
                  weight: FontWeight.w700,
                ),
              ],
            ),
            addVerticalSpacing(AppSpacing.medium),
            CustomText(
              text: 'Professional Information',
              size: HelperFunctions.isTabletDevice(context) ? 34.sp : 30.sp,
              weight: FontWeight.w700,
              color: context.blackColor,
              fontFamily: "Lato",
            ),
            CustomText(
              text: 'Please note that this information will be verified.',
              size: HelperFunctions.isTabletDevice(context) ? 12.sp : 14.sp,
              weight: FontWeight.w400,
              color: context.ashColor,
              fontFamily: "Lato",
            ),
            addVerticalSpacing(AppSpacing.medium),

            // Professional Title *
            CustomLabelTextField(
              hintText: "Enter professional title",
              labelText: "Professional Title",
              isRequired: true,
              radius: 30.r,
              boxHPadding: 12,
              textCtrl: titleCtrl,
            ),
            addVerticalSpacing(AppSpacing.medium),

            // Area(s) of Specialisation *
            _SelectChipsField(
              label: "Area(s) of Specialisation",
              hint: "Select area of specialisation",
              values: st.specialisations,
              onRemove: (v) => vm.update({
                'specialisations': [...st.specialisations]..remove(v),
              }),
              onOpenPicker: () async {
                final picked = await _showMultiSheet(
                  context: context,
                  title: "Area of specialisation",
                  options: specOptions,
                  selected: st.specialisations,
                );
                if (picked != null) vm.update({'specialisations': picked});
              },
            ),
            addVerticalSpacing(AppSpacing.medium),

            // Years of Experience *
            CustomLabelTextField(
              hintText: "Enter years of experience",
              labelText: "Years of Experience",
              isRequired: true,
              radius: 30.r,
              boxHPadding: 12.h,
              textCtrl: yearsCtrl,
              textInputForm: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
              onChange: (v) => vm.update({'years': int.tryParse(v ?? '')}),
            ),
            addVerticalSpacing(AppSpacing.medium),

            // Languages Spoken *
            _SelectChipsField(
              label: "Languages Spoken",
              hint: "Select language spoken",
              values: st.languages,
              onRemove: (v) => vm.update({
                'languages': [...st.languages]..remove(v)
              }),
              onOpenPicker: () async {
                final picked = await _showMultiSheet(
                  context: context,
                  title: "Languages Spoken",
                  options: langOptions,
                  selected: st.languages,
                );
                if (picked != null) vm.update({'languages': picked});
              },
            ),
            addVerticalSpacing(AppSpacing.medium),

            // Availability
            _AvailabilityTable(
              value: st.availability,
              onChanged: (days) => vm.update({'availability': days}),
            ),
            addVerticalSpacing(AppSpacing.medium),
            CustomLabelDropDown(
              labelText: "Consultation type(Free or paid)",
              hintText: "Select type",
              items: consultTypes,
              selectedText: st.consultType,
              radius: 30.r,
              onChange: (v) {
                if (v != null) {
                  vm.update({
                    'consultType': v,
                    'rate': (v == 'Free') ? null : st.rate,
                  });
                }
              },
            ),

            if (st.consultType == 'Paid') ...[
              addVerticalSpacing(AppSpacing.medium),
              CustomLabelDropDown(
                labelText: "Currency",
                hintText: st.currency ?? "Select",
                items: currencyTypes,
                selectedText: st.currency,
                radius: 30.r,
                onChange: (val) {
                  if (val != null) {
                    vm.update({'currency': val});
                  }
                },
              ),
              addHorizontalSpacing(AppSpacing.large),
              // Rate
              CustomLabelTextField(
                hintText: "\$ 0.00",
                labelText: "Consultation Amount (per hour)",
                radius: 30.r,
                boxHPadding: 12,
                textCtrl: rateCtrl,
                prefixIcon: Padding(
                  padding: EdgeInsets.only(left: 5.w),
                  child: Text(
                    "\$",
                    style: TextStyle(
                      color: context.textBlackColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                textInputForm: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                onChange: (v) => vm.update({'rate': v?.trim()}),
              ),
            ],

            addVerticalSpacing(AppSpacing.large),
          ],
        ),
      ),
    );
  }
}

/// ─────────────────────────────────────────────
/// Multi-select chips field (chips match brand)
/// ─────────────────────────────────────────────
class _SelectChipsField extends StatelessWidget {
  final String label;
  final String hint;
  final List<String> values;
  final void Function(String value) onRemove;
  final Future<void> Function() onOpenPicker;

  const _SelectChipsField({
    required this.label,
    required this.hint,
    required this.values,
    required this.onRemove,
    required this.onOpenPicker,
  });

  @override
  Widget build(BuildContext context) {
    final hasValues = values.isNotEmpty;
    final effectiveFillColor = (context.isDarkMode
        ? context.fieldColor.withValues(alpha: .6)
        : context.whiteColor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: "$label*",
          color: context.blackColor,
          fontFamily: "Lato",
          size: 14.sp,
          weight: FontWeight.w600,
        ),
        addVerticalSpacing(8),
        if (hasValues)
          Container(
            width: 1.sw,
            padding: EdgeInsets.only(
              left: 15.w,
              right: 5.w,
              top: 2.h,
              bottom: 2.h,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26.r),
              color: effectiveFillColor,
              border: Border.all(color: context.borderColor, width: 1.w),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: values.map((v) {
                      return Chip(
                        label: Text(
                          v,
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w400,
                            color: context.primaryColor,
                          ),
                        ),
                        deleteIcon: SvgPicture.asset(
                          AppImage.closeIcon,
                          height: 10.h,
                          width: 10.w,
                        ),
                        onDeleted: () => onRemove(v),
                        backgroundColor: HexColor('#F8F2FC'),
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: Colors.transparent,
                            width: 1,
                          ),
                        ),
                        labelPadding: EdgeInsets.symmetric(horizontal: 5.w),
                      );
                    }).toList(),
                  ),
                ),
                GestureDetector(
                  onTap: onOpenPicker,
                  child: SvgPicture.asset(
                    AppImage.dropDown,
                    height: 40.h,
                    width: 40.w,
                  ),
                ),
              ],
            ),
          ),
        if (!hasValues)
          _DropdownTriggerCard(
            hint: hasValues ? "Add more" : hint,
            onTap: onOpenPicker,
          ),
      ],
    );
  }
}

/// ─────────────────────────────────────────────
/// Trigger card (matches input look & feel)
/// ─────────────────────────────────────────────
class _DropdownTriggerCard extends StatelessWidget {
  final String hint;
  final VoidCallback onTap;
  const _DropdownTriggerCard({required this.hint, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(30.r),
      onTap: onTap,
      child: Container(
        height: 48.h,
        padding: EdgeInsets.only(
          left: 14.w,
          right: 5.w,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30.r),
          border: Border.all(color: context.borderColor),
          color: context.whiteColor,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                hint,
                style: GoogleFonts.lato(
                  color: context.textGreyColor.withValues(alpha: .8),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SvgPicture.asset(
              AppImage.dropDown,
              height: 40.h,
              width: 40.w,
            ),
          ],
        ),
      ),
    );
  }
}

/// ─────────────────────────────────────────────
/// Bottom sheets — brand colors, drag handle,
/// rounded top, subtle separators.
/// ─────────────────────────────────────────────
Future<List<String>?> _showMultiSheet({
  required BuildContext context,
  required String title,
  required List<String> options,
  required List<String> selected,
}) async {
  final Set<String> temp = {...selected};
  return showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.whiteColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            top: 8.h,
            left: 16.w,
            right: 16.w,
            bottom: 16.h + MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SheetGrip(),
              addVerticalSpacing(8),
              _SheetHeader(title: title, onClose: () => Navigator.pop(ctx)),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: options.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    color: Colors.transparent,
                  ),
                  itemBuilder: (_, i) {
                    final o = options[i];
                    final sel = temp.contains(o);
                    return InkWell(
                      onTap: () {
                        sel ? temp.remove(o) : temp.add(o);
                        (ctx as Element).markNeedsBuild();
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 10.h,
                          horizontal: 4.w,
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 20.h,
                              width: 20.w,
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: sel
                                        ? context.primaryColor
                                        : context.borderColor),
                                color: sel
                                    ? context.primaryColor
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: sel
                                  ? const Icon(Icons.check,
                                      size: 16, color: Colors.white)
                                  : null,
                            ),
                            SizedBox(width: 20.w),
                            Expanded(
                              child: Text(
                                o,
                                style: TextStyle(
                                  color: context.textBlackColor,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              addVerticalSpacing(12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: Size.fromHeight(48.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.pop(ctx, temp.toList()),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _SheetHeader extends StatelessWidget {
  final String title;
  final VoidCallback onClose;
  const _SheetHeader({required this.title, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title,
              style: TextStyle(
                color: context.textBlackColor,
                fontWeight: FontWeight.w700,
                fontSize: 16.sp,
              )),
        ),
        IconButton(
          onPressed: onClose,
          icon: Icon(Icons.close, color: context.ashColor),
        ),
      ],
    );
  }
}

class _SheetGrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40.w,
        height: 4.h,
        decoration: BoxDecoration(
          color: context.borderColor,
          borderRadius: BorderRadius.circular(100),
        ),
      ),
    );
  }
}

/// Availability (kept same layout, refined colors)
class _AvailabilityTable extends StatelessWidget {
  final List<DayAvailability> value;
  final ValueChanged<List<DayAvailability>> onChanged;

  const _AvailabilityTable({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    List<DayAvailability> update(int i, DayAvailability v) {
      final next = [...value];
      next[i] = v;
      return next;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: "Availability*",
          color: context.blackColor,
          fontFamily: "Lato",
          size: 14.sp,
          weight: FontWeight.w600,
        ),
        addVerticalSpacing(8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: context.borderColor),
            color: context.whiteColor,
          ),
          child: Column(
            children: [
              _headerRow(context),
              Divider(height: 1, color: context.borderColor),
              for (int i = 0; i < value.length; i++) ...[
                _dayRow(context, value[i], (v) => onChanged(update(i, v))),
                if (i != value.length - 1)
                  Divider(height: 1, color: context.borderColor),
              ]
            ],
          ),
        ),
      ],
    );
  }

  Widget _headerRow(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        child: Row(
          children: [
            Expanded(flex: 5, child: _h(context, "Available days")),
            Expanded(flex: 3, child: _h(context, "From(time)")),
            Expanded(flex: 3, child: _h(context, "To(time)")),
          ],
        ),
      );

  Widget _h(BuildContext context, String t) => CustomText(
        text: t,
        color: context.ashColor,
        size: 12.sp,
      );

  Widget _dayRow(BuildContext context, DayAvailability d,
      ValueChanged<DayAvailability> cb) {
    Future<void> pickFrom() async {
      final picked = await _pick12h(context, initial: d.from);
      if (picked != null) cb(d.copyWith(from: picked));
    }

    Future<void> pickTo() async {
      final picked = await _pick12h(context, initial: d.to);
      if (picked != null) cb(d.copyWith(to: picked));
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      child: Row(
        children: [
          // Day + checkbox
          Expanded(
            flex: 5,
            child: Row(
              children: [
                Checkbox(
                  value: d.enabled,
                  onChanged: (v) => cb(d.copyWith(enabled: v ?? false)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4)),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                  checkColor: context.whiteColor,
                  fillColor: WidgetStateProperty.resolveWith<Color?>(
                    (states) {
                      if (states.contains(WidgetState.selected)) {
                        return context.primaryColor;
                      }
                      return Colors.transparent;
                    },
                  ),
                  // Border color per state
                  side: BorderSide(
                    color:
                        d.enabled ? context.primaryColor : context.borderColor,
                    width: 1.w,
                  ),
                  // Ripple/hover overlay
                  overlayColor: WidgetStatePropertyAll(
                    context.primaryColor.withValues(alpha: .12),
                  ),
                ),
                addHorizontalSpacing(6),
                CustomText(
                  text: d.day,
                  color: context.textBlackColor,
                  size: 12.sp,
                ),
              ],
            ),
          ),

          // From
          Expanded(
            flex: 3,
            child: _timeBox(
              context,
              label: d.from,
              enabled: d.enabled,
              onTap: pickFrom,
            ),
          ),
          addHorizontalSpacing(8),

          // To
          Expanded(
            flex: 3,
            child: _timeBox(
              context,
              label: d.to,
              enabled: d.enabled,
              onTap: pickTo,
            ),
          ),
        ],
      ),
    );
  }

  /// Small rounded box that opens a 12h picker.
  Widget _timeBox(
    BuildContext context, {
    required String? label,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    final hasValue = (label != null && label.isNotEmpty);
    final showText = hasValue ? label : "00:00am";
    final textColor = enabled
        ? (hasValue ? context.textBlackColor : context.ashColor)
        : context.ashColor;
    final weight = hasValue && enabled ? FontWeight.w700 : FontWeight.w500;

    return IgnorePointer(
      ignoring: !enabled,
      child: Opacity(
        opacity: enabled ? 1 : .4,
        child: InkWell(
          borderRadius: BorderRadius.circular(10.r),
          onTap: onTap,
          child: Container(
            height: 38.h,
            alignment: Alignment.centerLeft,
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: context.borderColor),
              color: context.whiteColor,
            ),
            child: Text(
              showText,
              style: TextStyle(
                color: textColor,
                fontSize: 12.sp,
                fontWeight: weight,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ————— helpers —————

/// Opens a Material time picker in **12-hour** mode and returns a formatted string
/// like "01:30pm".
Future<String?> _pick12h(BuildContext context, {String? initial}) async {
  final TimeOfDay initialTod = initial != null
      ? _parse12h(initial) ?? const TimeOfDay(hour: 0, minute: 0)
      : const TimeOfDay(hour: 0, minute: 0);

  final res = await showTimePicker(
    context: context,
    initialTime: initialTod,
    initialEntryMode: TimePickerEntryMode.dial,
    builder: (ctx, child) {
      // Force 12h display irrespective of device settings
      final mq = MediaQuery.of(ctx);
      return MediaQuery(
        data: mq.copyWith(alwaysUse24HourFormat: false),
        child: Theme(data: Theme.of(ctx), child: child!),
      );
    },
  );

  if (res == null) return null;
  return _format12h(res);
}

/// Formats TimeOfDay to "hh:mmam/pm"
String _format12h(TimeOfDay t) {
  final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod; // 12-hour
  final mm = t.minute.toString().padLeft(2, '0');
  final hh = h.toString().padLeft(2, '0');
  final suffix = t.period == DayPeriod.am ? 'am' : 'pm';
  return "$hh:$mm$suffix";
}

/// Parses "hh:mmam/pm" → TimeOfDay
TimeOfDay? _parse12h(String s) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})(am|pm)$', caseSensitive: false)
      .firstMatch(s.trim());
  if (m == null) return null;
  var h = int.parse(m.group(1)!);
  final min = int.parse(m.group(2)!);
  final am = m.group(3)!.toLowerCase() == 'am';
  if (h == 12) h = 0; // 12am → 0
  final hour24 =
      am ? h : h + 12; // pm adds 12 except 12pm handled by h==12→0 rule above
  return TimeOfDay(hour: hour24 % 24, minute: min);
}
