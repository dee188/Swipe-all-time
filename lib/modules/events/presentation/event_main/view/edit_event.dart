import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers_two.dart';
import 'package:swipe/modules/events/data/event_provider.dart';
import 'package:swipe/modules/events/data/model/event_req_model.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/events_widget_exporter.dart';

class EditEventView extends HookConsumerWidget {
  final EventRequestModel event;

  const EditEventView({super.key, required this.event});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsNotifier = ref.read(serverEventsProvider.notifier);
    final eventsState = ref.watch(serverEventsProvider);
    final activeIndex = useState(0);
    final isLoading = eventsState.isUpdating;

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final textCtrl = ref.read(textControllersProviderTwo.notifier);

        // hydrate controllers AFTER first frame
        textCtrl.getTextController(TextControllerStrings.eventName).text =
            event.title ?? '';
        textCtrl
            .getTextController(TextControllerStrings.eventDescription)
            .text = event.description ?? '';
        textCtrl.getTextController(TextControllerStrings.location).text =
            event.address ?? '';
        textCtrl
            .getTextController(TextControllerStrings.locationPostalCode)
            .text = event.postalCode ?? '';
        textCtrl.getTextController(TextControllerStrings.eventDate).text =
            event.date ?? '';
        textCtrl.getTextController(TextControllerStrings.eventTime).text =
            event.time ?? '';
        textCtrl.getTextController(TextControllerStrings.eventDuration).text =
            event.duration?.toString() ?? '';
        textCtrl
            .getTextController(TextControllerStrings.eventMaxParticipant)
            .text = event.maxParticipant?.toString() ?? '';
        textCtrl
            .getTextController(TextControllerStrings.eventRequiredItems)
            .text = event.requiredItems ?? '';
        textCtrl.getTextController(TextControllerStrings.eventPrice).text =
            event.amount ?? '';

        // also update provider safely after frame
        ref.read(serverEventsProvider.notifier).setActiveEvent(event);
      });

      return null;
    }, const []);

    final pages = const [
      FirstCreateEventBox(),
      SecondCreateEventBox(),
      CreateEventPreviewBox(),
    ];

    void persistEventRequest() {
      final textCtrl = ref.read(textControllersProviderTwo.notifier);
      final updated = EventRequestModel(
        eventId: event.eventId,
        userId: event.userId,
        title: textCtrl.getTextController(TextControllerStrings.eventName).text,
        description: textCtrl
            .getTextController(TextControllerStrings.eventDescription)
            .text,
        address:
            textCtrl.getTextController(TextControllerStrings.location).text,
        postalCode: textCtrl
            .getTextController(TextControllerStrings.locationPostalCode)
            .text,
        date: textCtrl.getTextController(TextControllerStrings.eventDate).text,
        time: textCtrl.getTextController(TextControllerStrings.eventTime).text,
        duration: int.tryParse(textCtrl
                .getTextController(TextControllerStrings.eventDuration)
                .text) ??
            0,
        maxParticipant: int.tryParse(textCtrl
                .getTextController(TextControllerStrings.eventMaxParticipant)
                .text) ??
            0,
        requiredItems: textCtrl
            .getTextController(TextControllerStrings.eventRequiredItems)
            .text,
        amount:
            textCtrl.getTextController(TextControllerStrings.eventPrice).text,
        type: eventsState.activeEventRequestModel?.type ?? "Free",
        currency: eventsState.activeEventRequestModel?.currency,
        image: eventsState.activeEventRequestModel?.image ?? event.image,
        geoLocation: event.geoLocation,
        city: event.city,
        country: event.country,
      );

      ref.read(serverEventsProvider.notifier).setActiveEvent(updated);
    }

    void handleContinue() {
      persistEventRequest();

      if (activeIndex.value < pages.length - 1) {
        activeIndex.value++;
      } else {
        final updatedModel =
            ref.read(serverEventsProvider).activeEventRequestModel;
        if (updatedModel != null) {
          eventsNotifier.updateEvent(updatedModel.toJson());
        } else {
          ToastNotification.showCustomNotification(
            context,
            title: "Missing data",
            subTitle: "Please fill all fields before updating event",
            isSuccess: false,
          );
        }
      }
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (activeIndex.value > 0) {
          activeIndex.value--;
        } else {
          Get.back();
          // Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: context.backgroundColor,
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: const AppBarTitleText(label: "Edit Event"),
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 20.w,
            vertical: 10.h,
          ),
          child: SwipeButton(
            width: 1.sw,
            loading: isLoading,
            loaderColor: context.whiteColor,
            text: activeIndex.value == 2 ? "Update Event" : "Continue",
            onClick: handleContinue,
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: Constants.pageHorizontalPadding,
          ),
          child: Column(
            children: [
              addVerticalSpacing(AppSpacing.medium),
              CreateEventProgressRow(activeIndex: activeIndex.value),
              addVerticalSpacing(AppSpacing.xLarge),
              pages[activeIndex.value],
              addVerticalSpacing(AppSpacing.large),
            ],
          ),
        ),
      ),
    );
  }
}
