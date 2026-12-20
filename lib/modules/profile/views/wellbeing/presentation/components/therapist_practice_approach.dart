import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/profile/view_model/welbeing_notifier.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/therapist_view_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_post_req.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/therapist_update_req.dart';

/// -------------------- VIEW --------------------

class TherapyApproachStep extends StatefulHookConsumerWidget {
  const TherapyApproachStep({super.key});

  @override
  ConsumerState<TherapyApproachStep> createState() =>
      _TherapyApproachStepState();
}

class _TherapyApproachStepState extends ConsumerState<TherapyApproachStep> {
  final List<String> _modes = const [
    'Online',
    'Physical',
  ];
  final List<String> _ynm = const [
    'Yes',
    'No',
    'Maybe',
  ];

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(therapyApproachProvider);
    final vm = ref.read(therapyApproachProvider.notifier);
    final state = ref.watch(therapistsViewModelProvider);
    final notifier = ref.read(therapistsViewModelProvider.notifier);

    // controllers
    final approachesCtrl = useTextEditingController(text: st.approaches ?? '');
    final agesCtrl = useTextEditingController(text: st.ageGroups ?? '');
    final promptCtrl = useTextEditingController(text: st.prompt ?? '');

    // sync text → state
    useEffect(() {
      void s1() => vm.update({'approaches': _valOrNull(approachesCtrl.text)});
      void s2() => vm.update({'ageGroups': _valOrNull(agesCtrl.text)});
      void s3() => vm.update({'prompt': _valOrNull(promptCtrl.text)});
      approachesCtrl.addListener(s1);
      agesCtrl.addListener(s2);
      promptCtrl.addListener(s3);
      return () {
        approachesCtrl.removeListener(s1);
        agesCtrl.removeListener(s2);
        promptCtrl.removeListener(s3);
      };
    }, [approachesCtrl, agesCtrl, promptCtrl]);

    bool isValid() {
      final approachesOk = (st.approaches?.trim().isNotEmpty ?? false);
      final agesOk = (st.ageGroups?.trim().isNotEmpty ?? false);
      final modesOk = st.sessionModes.isNotEmpty;
      final crisisOk =
          (st.crisisResponse != null && st.crisisResponse!.isNotEmpty);
      final promptOk = (st.prompt?.trim().isNotEmpty ?? false);

      return approachesOk && agesOk && modesOk && crisisOk && promptOk;
    }

    String? firstMissingField() {
      if (st.approaches?.trim().isNotEmpty != true) {
        return "Please describe your therapeutic approach (e.g., CBT, DBT, Person-centred).";
      }

      if (st.ageGroups?.trim().isNotEmpty != true) {
        return "Please specify the age groups you work with (Children, Teens, Adults, etc).";
      }

      if (st.sessionModes.isEmpty) {
        return "Please select at least one session mode (Online or Physical).";
      }

      if (st.crisisResponse == null || st.crisisResponse!.isEmpty) {
        return "Please select whether you are open to crisis or emergency intervention.";
      }

      if (st.prompt?.trim().isNotEmpty != true) {
        return "Please write a short prompt for your clients.";
      }

      return null;
    }

    final isLoading = state.isPostingTherapist || state.isUpdatingTherapist;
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
          text: "Submit",
          width: 1.sw,
          loading: isLoading,
          onClick: isValid() && !st.submitting
              ? () async {
                  if (st.isCreatePath != true) {
                    final postReq = buildTherapistApplicationRequest(ref);
                    log.d('THIS IS CREATE BODY ${postReq.toJson()}');
                    await notifier.postTherapist(body: postReq.toJson());
                  } else {
                    final updateReq = buildTherapistUpdateRequest(ref);
                    log.d('THIS IS UPDATE BODY ${updateReq.toJson()}');
                    await notifier.updateTherapist(
                      therapistId: HiveStorage.userId.toString(),
                      body: updateReq.toJson(),
                    );
                  }
                }
              : () {
                  final msg = firstMissingField() ??
                      "Please complete all required fields before submitting.";
                  ToastNotification.showSimpleNotification(title: msg);
                },
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
            horizontal: Constants.pageHorizontalPadding, vertical: 40.h),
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
                    child:
                        Center(child: SvgPicture.asset(AppImage.mainBackIcon)),
                  ),
                ),
                CustomText(
                  text: "4 of 4",
                  size: 16.sp,
                  color: context.ashColor,
                  weight: FontWeight.w700,
                ),
              ],
            ),
            addVerticalSpacing(AppSpacing.medium),
            CustomText(
              text: "Therapy Approach &\nPractice",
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

            // Approaches (text)
            CustomLabelTextField(
              labelText:
                  "What therapeutic approach(es) do you use? (e.g., CBT, DBT, Psychodynamic, Person-centred)",
              hintText: "Enter approach",
              radius: 30.r,
              boxHPadding: 8,
              textCtrl: approachesCtrl,
            ),
            addVerticalSpacing(AppSpacing.medium),

            // Age groups (text)
            CustomLabelTextField(
              labelText:
                  "What age groups do you work with? (Children, Teens, Adults, Seniors)",
              hintText: "Enter age group",
              radius: 30.r,
              boxHPadding: 8,
              textCtrl: agesCtrl,
            ),
            addVerticalSpacing(AppSpacing.medium),

            // Session modes* (multi-select chips with dropdown card)
            _SelectChipsField(
              label: "What is/are your session mode(s)?*",
              hint: "Select session mode",
              values: st.sessionModes,
              onRemove: (v) => vm.update({
                'sessionModes': [...st.sessionModes]..remove(v),
              }),
              onOpenPicker: () async {
                final picked = await _showMultiSheet(
                  context: context,
                  title: "Session mode",
                  options: _modes,
                  selected: st.sessionModes,
                );
                if (picked != null) vm.update({'sessionModes': picked});
              },
            ),
            addVerticalSpacing(AppSpacing.medium),

            // Crisis intervention* (single select in dropdown card)
            _SingleSelectField(
              label: "Are you open to emergency or crisis intervention?*",
              hint: "Select response",
              value: st.crisisResponse,
              onOpenPicker: () async {
                final picked = await _showSingleSheet(
                  context: context,
                  title: "Emergency / Crisis intervention",
                  options: _ynm,
                  selected: st.crisisResponse,
                );
                if (picked != null) vm.update({'crisisResponse': picked});
              },
            ),
            addVerticalSpacing(AppSpacing.medium),

            // Prompt* (multiline)
            CustomLabelTextField(
              labelText:
                  "Write a short prompt on what your clients can ask you.",
              hintText: "Enter description",
              radius: 10.r,
              minLines: 5,
              noMaxLine: true,
              boxHPadding: 8,
              isRequired: true,
              textCtrl: promptCtrl,
              textInputForm: [LengthLimitingTextInputFormatter(800)],
            ),

            addVerticalSpacing(AppSpacing.large),
          ],
        ),
      ),
    );
  }

  String? _valOrNull(String v) {
    final t = v.trim();
    return t.isEmpty ? null : t;
  }
}

/// ─────────────────────────────────────────────
/// Multi-select field (chips in a pill + dropdown trigger)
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
    final fillColor = context.whiteColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: label,
          color: context.blackColor,
          fontFamily: "Lato",
          size: 14.sp,
          weight: FontWeight.w600,
        ),
        addVerticalSpacing(8),
        if (hasValues)
          Container(
            width: 1.sw,
            padding:
                EdgeInsets.only(left: 15.w, right: 5.w, top: 2.h, bottom: 2.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26.r),
              color: fillColor,
              border: Border.all(color: context.borderColor, width: 1.w),
            ),
            child: Row(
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
                        deleteIcon: SvgPicture.asset(AppImage.closeIcon,
                            height: 10.h, width: 10.w),
                        onDeleted: () => onRemove(v),
                        backgroundColor: HexColor('#F8F2FC'),
                        shape: const StadiumBorder(
                            side: BorderSide(color: Colors.transparent)),
                        labelPadding: EdgeInsets.symmetric(horizontal: 5.w),
                      );
                    }).toList(),
                  ),
                ),
                GestureDetector(
                  onTap: onOpenPicker,
                  child: SvgPicture.asset(AppImage.dropDown,
                      height: 40.h, width: 40.w),
                ),
              ],
            ),
          ),
        if (!hasValues)
          _DropdownTriggerCard(
            hint: hint,
            onTap: onOpenPicker,
          ),
      ],
    );
  }
}

/// Single select trigger (looks like your inputs)
class _SingleSelectField extends StatelessWidget {
  final String label;
  final String hint;
  final String? value;
  final Future<void> Function() onOpenPicker;

  const _SingleSelectField({
    required this.label,
    required this.hint,
    required this.value,
    required this.onOpenPicker,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null && value!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: label,
          color: context.blackColor,
          fontFamily: "Lato",
          size: 14.sp,
          weight: FontWeight.w600,
        ),
        addVerticalSpacing(8),
        InkWell(
          borderRadius: BorderRadius.circular(30.r),
          onTap: onOpenPicker,
          child: Container(
            height: 48.h,
            padding: EdgeInsets.only(left: 14.w, right: 5.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30.r),
              border: Border.all(color: context.borderColor),
              color: context.whiteColor,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    hasValue ? value! : hint,
                    style: TextStyle(
                      color: hasValue
                          ? context.textBlackColor
                          : context.textGreyColor.withValues(alpha: .8),
                      fontSize: 14.sp,
                      fontWeight: hasValue ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                SvgPicture.asset(AppImage.dropDown, height: 40.h, width: 40.w),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Trigger card used by chip field when empty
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
        padding: EdgeInsets.only(left: 14.w, right: 5.w),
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
                style: TextStyle(
                  color: context.textGreyColor.withValues(alpha: .8),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SvgPicture.asset(AppImage.dropDown, height: 40.h, width: 40.w),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet — MULTI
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
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: options.length,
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
                            vertical: 10.h, horizontal: 4.w),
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

/// Bottom sheet — SINGLE
Future<String?> _showSingleSheet({
  required BuildContext context,
  required String title,
  required List<String> options,
  required String? selected,
}) async {
  String? temp = selected;
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: context.whiteColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SheetGrip(),
              addVerticalSpacing(8),
              _SheetHeader(title: title, onClose: () => Navigator.pop(ctx)),
              ...options.map((o) {
                final sel = temp == o;
                return InkWell(
                  onTap: () {
                    temp = o;
                    Navigator.pop(ctx, temp);
                  },
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(vertical: 12.h, horizontal: 4.w),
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
                            color:
                                sel ? context.primaryColor : Colors.transparent,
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
              }),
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
          child: Text(
            title,
            style: TextStyle(
              color: context.textBlackColor,
              fontWeight: FontWeight.w700,
              fontSize: 16.sp,
            ),
          ),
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
