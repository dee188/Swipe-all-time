import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers_two.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/events/data/event_provider.dart';
import 'package:swipe/modules/events/data/model/event_req_model.dart';

class SecondCreateEventBox extends HookConsumerWidget {
  final bool isPreview;
  const SecondCreateEventBox({super.key, this.isPreview = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textCtrlNotifier = ref.read(textControllersProviderTwo.notifier);
    final eventsState = ref.watch(serverEventsProvider);
    final eventsNotifier = ref.read(serverEventsProvider.notifier);

    final currentModel = eventsState.activeEventRequestModel;
    final eventTypes = ["Free", "Paid"];
    final currencyType = ["USD", "EUR", "GBP", "NGN"];

    void updateModel({
      String? imagePath,
      String? eventType,
      String? eventCurrency,
    }) {
      final updatedModel = EventRequestModel(
        userId: currentModel?.userId,
        title: currentModel?.title,
        description: currentModel?.description,
        address: currentModel?.address,
        postalCode: currentModel?.postalCode,
        date: currentModel?.date,
        time: currentModel?.time,
        duration: int.tryParse(
              textCtrlNotifier
                  .getTextController(TextControllerStrings.eventDuration)
                  .text,
            ) ??
            0,
        maxParticipant: int.tryParse(
              textCtrlNotifier
                  .getTextController(TextControllerStrings.eventMaxParticipant)
                  .text,
            ) ??
            0,
        type: eventType ?? currentModel?.type ?? "Free", // ✅ correctly set type
        currency: eventCurrency ?? currentModel?.currency,
        amount: textCtrlNotifier
            .getTextController(TextControllerStrings.eventPrice)
            .text,
        requiredItems: textCtrlNotifier
            .getTextController(TextControllerStrings.eventRequiredItems)
            .text,
        image: imagePath ?? currentModel?.image,
        geoLocation: currentModel?.geoLocation,
        city: currentModel?.city,
        country: currentModel?.country,
      );

      eventsNotifier.updateDraftEvent(updatedModel);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomLabelTextField(
          hintText: "Enter event duration",
          labelText: "Estimated event duration (hours)",
          isReadOnly: isPreview,
          isNumber: true,
          labelWeight: FontWeight.w500,
          textCtrl: textCtrlNotifier
              .getTextController(TextControllerStrings.eventDuration),
          onChange: (_) => updateModel(),
        ),
        addVerticalSpacing(AppSpacing.medium),
        Row(
          children: [
            Expanded(
              child: CustomLabelTextField(
                hintText: "Enter limit",
                labelText: "Maximum participant",
                isReadOnly: isPreview,
                isNumber: true,
                labelWeight: FontWeight.w500,
                textCtrl: textCtrlNotifier.getTextController(
                    TextControllerStrings.eventMaxParticipant),
                onChange: (_) => updateModel(),
              ),
            ),
            addHorizontalSpacing(AppSpacing.medium),
            Expanded(
              child: CustomLabelDropDown(
                labelText: "Event type",
                hintText: "Free",
                items: eventTypes,
                selectedText: currentModel?.type ?? "Free", // ✅ bind to model
                isReadOnly: isPreview,
                onChange: (val) {
                  updateModel(eventType: val);
                },
              ),
            ),
          ],
        ),
        if ((currentModel?.type ?? "Free") == "Paid") ...[
          addVerticalSpacing(AppSpacing.medium),
          Row(
            children: [
              Expanded(
                child: CustomLabelDropDown(
                  hintText: "Currency",
                  selectedText: eventsState.selectedCurrency ?? "USD",
                  labelText: "Currency",
                  isReadOnly: isPreview,
                  isDropFullWidth: false,
                  labelWeight: FontWeight.w500,
                  items: currencyType,
                  onChange: (val) => updateModel(eventCurrency: val),
                ),
              ),
              addHorizontalSpacing(AppSpacing.medium),
              Expanded(
                child: CustomLabelTextField(
                  hintText: "Amount",
                  labelText: "Enter amount",
                  isReadOnly: isPreview,
                  isNumber: true,
                  labelWeight: FontWeight.w500,
                  textInputForm: [MoneyInputFormatter()],
                  textCtrl: textCtrlNotifier
                      .getTextController(TextControllerStrings.eventPrice),
                  onChange: (_) => updateModel(),
                ),
              ),
            ],
          ),
        ],
        addVerticalSpacing(AppSpacing.medium),
        CustomLabelTextField(
          hintText: "Enter required items",
          labelText: "Required items",
          isReadOnly: isPreview,
          labelWeight: FontWeight.w500,
          textCtrl: textCtrlNotifier
              .getTextController(TextControllerStrings.eventRequiredItems),
          onChange: (_) => updateModel(),
        ),
        addVerticalSpacing(AppSpacing.medium),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: "Upload event image",
              weight: FontWeight.w500,
            ),
            addVerticalSpacing(5),
            EventImagePicker(
              imagePath: currentModel?.image,
              isPreview: isPreview,
              onImagePicked: (pickedFilePath) {
                final updatedModel =
                    (currentModel ?? EventRequestModel()).copyWith(
                  image: pickedFilePath,
                );

                eventsNotifier.updateDraftEvent(updatedModel);
                updateModel(imagePath: pickedFilePath);
              },
            ),
          ],
        ),
        addVerticalSpacing(isPreview ? AppSpacing.medium : AppSpacing.large),
      ],
    );
  }
}

class EventImagePicker extends StatelessWidget {
  final String? imagePath;
  final ValueChanged<String> onImagePicked;
  final bool isPreview;

  const EventImagePicker({
    super.key,
    this.imagePath,
    required this.onImagePicked,
    this.isPreview = false,
  });

  Future<void> _pickFromGallery(BuildContext context) async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) onImagePicked(picked.path);
  }

  Future<void> _pickFromCamera(BuildContext context) async {
    final picked = await ImagePicker().pickImage(source: ImageSource.camera);
    if (picked != null) onImagePicked(picked.path);
  }

  Future<void> _pickFromFiles(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );
    if (result != null && result.files.single.path != null) {
      onImagePicked(result.files.single.path!);
    }
  }

  void _openPickerSheet(BuildContext context) {
    if (isPreview) return;
    showCupertinoModalPopup(
      context: context,
      builder: (context) {
        return CupertinoActionSheet(
          title: CustomText(
            text: "Upload Event Banner",
            size: 10.sp,
            fontFamily: "Lato",
            color: HexColor("#A786BE"),
          ),
          actions: [
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(context);
                _pickFromCamera(context);
              },
              child: CustomText(
                text: "Take Photo",
                size: 12.sp,
                fontFamily: "Lato",
                color: HexColor("#A786BE"),
              ),
            ),
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(context);
                _pickFromGallery(context);
              },
              child: CustomText(
                text: "Choose from Gallery",
                size: 12.sp,
                fontFamily: "Lato",
                color: HexColor("#A786BE"),
              ),
            ),
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(context);
                _pickFromFiles(context);
              },
              child: CustomText(
                text: "Browse Files",
                size: 12.sp,
                fontFamily: "Lato",
                color: HexColor("#A786BE"),
              ),
            ),
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(context),
              child: CustomText(
                text: "Cancel",
                size: 12.sp,
                fontFamily: "Lato",
                color: ThemeColors.redColor,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = imagePath != null && imagePath!.isNotEmpty;

    return GestureDetector(
      onTap: () => _openPickerSheet(context),
      behavior: HitTestBehavior.opaque,
      child: hasImage
          ? Container(
              height: 1.sh * .2,
              width: 1.sw,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: FileImage(File(imagePath!)),
                  fit: BoxFit.cover,
                ),
              ),
              alignment: Alignment.center,
              child: isPreview
                  ? null // ✅ no overlay text in preview
                  : Container(
                      padding: const EdgeInsets.all(8),
                      color: Colors.black45,
                      child: const Text(
                        "Tap to change image",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
            )
          : DottedBorder(
              options: RoundedRectDottedBorderOptions(
                radius: Radius.circular(12.r),
                padding: EdgeInsets.all(4.sp),
                color: HexColor("#D0D5DD"),
              ),
              child: Container(
                height: 1.sh * .2,
                width: 1.sw,
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 28.r,
                      backgroundColor: context.pictureBoxColor,
                      child: IconBuilder(
                        iconPath: AppImage.uploadPhoto,
                        noColor: true,
                      ),
                    ),
                    addVerticalSpacing(AppSpacing.medium),
                    CustomText(
                      text: isPreview ? "No image selected" : "Click to upload",
                      weight: FontWeight.w600,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
