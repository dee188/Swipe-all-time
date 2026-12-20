import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/date_input_formatter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers_two.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/events/data/event_provider.dart';
import 'package:swipe/modules/events/data/model/event_req_model.dart';

class FirstCreateEventBox extends HookConsumerWidget {
  final bool isPreview;
  const FirstCreateEventBox({super.key, this.isPreview = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textCtrlNotifier = ref.read(textControllersProviderTwo.notifier);
    final eventsState = ref.watch(serverEventsProvider);

    final selectedDateTime = useState<DateTime?>(null);

    useEffect(() {
      final existing = eventsState.activeEventRequestModel;
      if (existing != null) {
        textCtrlNotifier
            .getTextController(TextControllerStrings.eventName)
            .text = existing.title ?? '';
        textCtrlNotifier
            .getTextController(TextControllerStrings.eventDescription)
            .text = existing.description ?? '';
        textCtrlNotifier
            .getTextController(TextControllerStrings.location)
            .text = existing.address ?? '';
        textCtrlNotifier
            .getTextController(TextControllerStrings.locationPostalCode)
            .text = existing.postalCode ?? '';
        textCtrlNotifier
            .getTextController(TextControllerStrings.eventDate)
            .text = existing.date ?? '';
        textCtrlNotifier
            .getTextController(TextControllerStrings.eventTime)
            .text = existing.time ?? '';
      }
      return null;
    }, const []);

    void updateModel() {
      final updatedModel = EventRequestModel(
        userId: eventsState.activeEventRequestModel?.userId,
        title: textCtrlNotifier
            .getTextController(TextControllerStrings.eventName)
            .text,
        description: textCtrlNotifier
            .getTextController(TextControllerStrings.eventDescription)
            .text,
        address: textCtrlNotifier
            .getTextController(TextControllerStrings.location)
            .text,
        postalCode: textCtrlNotifier
            .getTextController(TextControllerStrings.locationPostalCode)
            .text,
        date: textCtrlNotifier
            .getTextController(TextControllerStrings.eventDate)
            .text,
        time: textCtrlNotifier
            .getTextController(TextControllerStrings.eventTime)
            .text,
      );

      ref.read(serverEventsProvider.notifier).updateDraftEvent(updatedModel);
    }

    return Column(
      children: [
        CustomLabelTextField(
          hintText: "Enter event title",
          labelText: "Event title/Name",
          labelWeight: FontWeight.w500,
          isReadOnly: isPreview,
          textCtrl: textCtrlNotifier
              .getTextController(TextControllerStrings.eventName),
          onChange: (_) => updateModel(),
        ),
        addVerticalSpacing(AppSpacing.medium),
        CustomLabelTextField(
          hintText: "Enter event description here",
          labelText: "Event description",
          isReadOnly: isPreview,
          noMaxLine: true,
          minLines: 3,
          radius: 10.r,
          labelWeight: FontWeight.w500,
          textInputForm: [
            LengthLimitingTextInputFormatter(250),
          ],
          textCtrl: textCtrlNotifier
              .getTextController(TextControllerStrings.eventDescription),
          onChange: (_) => updateModel(),
        ),
        addVerticalSpacing(AppSpacing.medium),
        // InputAddressBoxTwo(
        //   hintText: "Enter event location",
        //   label: "Location",
        //   isReadOnly: isPreview,
        //   searchCtrl: textCtrlNotifier
        //       .getTextController(TextControllerStrings.location),
        //   onChanged: (_) => updateModel(),
        // ),
        CustomLabelTextField(
          hintText: "Enter event location",
          labelText: "Location",
          isReadOnly: isPreview,
          noMaxLine: true,
          labelWeight: FontWeight.w500,
          textCtrl: textCtrlNotifier
              .getTextController(TextControllerStrings.location),
          onChange: (_) => updateModel(),
        ),
        20.verticalSpace,
        CustomLabelTextField(
          hintText: "Location postal code",
          labelText: "Portal Code",
          isReadOnly: isPreview,
          noMaxLine: true,
          labelWeight: FontWeight.w500,
          textCtrl: textCtrlNotifier
              .getTextController(TextControllerStrings.locationPostalCode),
          onChange: (_) => updateModel(),
        ),
        addVerticalSpacing(AppSpacing.large),
        Row(
          children: [
            Expanded(
              child: CustomLabelTextField(
                hintText: "DD/MM/YYYY",
                labelText: "Event date",
                isReadOnly: isPreview,
                textInputForm: [
                  LengthLimitingTextInputFormatter(10), // DD/MM/YYYY
                  DateInputFormatter(),
                ],
                labelWeight: FontWeight.w500,
                padding: EdgeInsets.only(
                  left: 15.w,
                  right: 3.w,
                  top: 0.h,
                  bottom: 0.h,
                ),
                suffixIcon: IconBuilder(
                  iconPath: AppImage.pickedDate,
                  noColor: true,
                  onTapped: () {
                    _showDatePickerDialog(
                      context,
                      textCtrlNotifier,
                      selectedDateTime,
                      onSaved: updateModel,
                    );
                  },
                ),
                textCtrl: textCtrlNotifier
                    .getTextController(TextControllerStrings.eventDate),
                onChange: (_) => updateModel(),
              ),
            ),
            addHorizontalSpacing(AppSpacing.medium),
            Expanded(
              child: CustomLabelTextField(
                hintText: "HH:MM",
                labelText: "Event time (24 hrs)",
                isReadOnly: isPreview,
                textInputForm: [TimeTextInputFormatter2()],
                labelWeight: FontWeight.w500,
                padding: EdgeInsets.only(
                  left: 15.w,
                  right: 3.w,
                  top: 0.h,
                  bottom: 0.h,
                ),
                suffixIcon: IconBuilder(
                  iconPath: AppImage.dropDown,
                  noColor: true,
                ),
                textCtrl: textCtrlNotifier
                    .getTextController(TextControllerStrings.eventTime),
                onChange: (_) => updateModel(),
              ),
            ),
          ],
        ),
        addVerticalSpacing(isPreview ? AppSpacing.medium : AppSpacing.xxLarge),
      ],
    );
  }

  void _showDatePickerDialog(
    BuildContext context,
    TextControllersNotifier textCtrlNotifier,
    ValueNotifier<DateTime?> selectedDate, {
    VoidCallback? onSaved,
  }) {
    showCustomDialog(
      context,
      child: Container(
        width: context.deviceWidth * .8,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.medium,
          vertical: AppSpacing.large,
        ),
        decoration: BoxDecoration(
          color: context.backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            SelectDateBox(
              minDate: DateTime.now(),
              maxDate: DateTime(DateTime.now().year + 2),
              onChanged: (DateTime? dateTime) {
                selectedDate.value = dateTime;
              },
            ),
            addVerticalSpacing(AppSpacing.medium),
            SwipeButton(
              width: 200,
              text: "Save",
              onClick: () {
                if (selectedDate.value == null) {
                  Get.close(1);
                  return;
                }
                textCtrlNotifier
                        .getTextController(TextControllerStrings.eventDate)
                        .text =
                    DateFormat("yyyy-MM-dd").format(selectedDate.value!);
                onSaved?.call();
                Get.close(1);
              },
            ),
          ],
        ),
      ),
    );
  }
}
