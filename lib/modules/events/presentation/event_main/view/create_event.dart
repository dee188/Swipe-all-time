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
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers_two.dart';
import 'package:swipe/modules/events/data/event_provider.dart';
import 'package:swipe/modules/events/data/model/event_req_model.dart';
import 'package:swipe/modules/events/presentation/event_main/view_model/event_notifier.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/events_widget_exporter.dart';
import 'package:swipe/modules/events/view_model.dart/create_event_validator.dart';

class CreateEventView extends HookConsumerWidget {
  const CreateEventView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsNotifier = ref.read(serverEventsProvider.notifier);
    final eventsState = ref.watch(serverEventsProvider);

    final activeIndex = useState(0);
    final isLoading = eventsState.isCreating;

    useEffect(() {
      // Run everything after the widget tree is fully built
      Future.microtask(() {
        final textCtrlNotifier = ref.read(textControllersProviderTwo.notifier);
        [
          TextControllerStrings.eventName,
          TextControllerStrings.eventDescription,
          TextControllerStrings.eventDate,
          TextControllerStrings.eventTime,
          TextControllerStrings.location,
          TextControllerStrings.locationPostalCode,
          TextControllerStrings.eventDuration,
          TextControllerStrings.eventMaxParticipant,
          TextControllerStrings.eventPrice,
          TextControllerStrings.eventRequiredItems,
        ].forEach(textCtrlNotifier.initializeTextController);

        eventsNotifier.initializeEventData();
      });

      return null;
    }, []);

    final canProceed = ref.watch(createEventValidatorProvider);
    final pages = const [
      FirstCreateEventBox(),
      SecondCreateEventBox(),
      CreateEventPreviewBox(),
    ];

    void persistEventRequest() {
      final model = _buildEventRequest(ref);
      eventsNotifier.updateDraftEvent(model);
    }

    bool validateCurrentStep() {
      final model = _buildEventRequest(ref);
      if (activeIndex.value == 0) {
        final isTitleEmpty = model.title?.trim().isEmpty ?? true;
        final isAddressEmpty = model.address?.trim().isEmpty ?? true;
        final isDateEmpty = model.date?.trim().isEmpty ?? true;

        if (isTitleEmpty || isAddressEmpty || isDateEmpty) {
          ToastNotification.showCustomNotification(
            context,
            title: "Missing required fields",
            subTitle: "Please provide event title, location, and date",
            isSuccess: false,
          );
          return false;
        }
      }
      if (activeIndex.value == 1 && model.maxParticipant! <= 0) {
        ToastNotification.showCustomNotification(
          context,
          title: "Invalid data",
          subTitle: "Please specify maximum participants",
          isSuccess: false,
        );
        return false;
      }
      return true;
    }

    Future<void> handleContinue() async {
      if (!validateCurrentStep()) return;
      persistEventRequest();

      if (activeIndex.value < pages.length - 1) {
        activeIndex.value++;
      } else {
        final request = eventsState.activeEventRequestModel;
        if (request == null) {
          Get.snackbar(
            "Missing data",
            "Unable to create event. Please fill required fields.",
          );
          return;
        }

        final success = await eventsNotifier.createEvent(request.toJson());
        if (success) {
          Future.microtask(() {
            ref.read(serverEventsProvider.notifier).initializeEventData();
          });
          Get.back();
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
        }
      },
      child: Scaffold(
        backgroundColor: context.backgroundColor,
        resizeToAvoidBottomInset: true,
        appBar: AppBar(title: const AppBarTitleText(label: "Create Event")),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
          child: AbsorbPointer(
            absorbing: isLoading,
            child: SwipeButton(
              width: 1.sw,
              text: isLoading
                  ? "Creating..."
                  : (activeIndex.value == pages.length - 1
                      ? "Create Event"
                      : "Continue"),
              color: context.secondaryColor,
              textColor: context.whiteColor,
              loaderColor: context.whiteColor,
              loading: isLoading,
              onClick: (!isLoading && canProceed) ? handleContinue : null,
            ),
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

  EventRequestModel _buildEventRequest(WidgetRef ref) {
    final textCtrl = ref.read(textControllersProviderTwo.notifier);
    final eventState = ref.read(eventLocalProvider);
    final state = ref.watch(serverEventsProvider);

    return EventRequestModel(
      userId: HiveStorage.userId,
      title: textCtrl.getTextController(TextControllerStrings.eventName).text,
      description: textCtrl
          .getTextController(TextControllerStrings.eventDescription)
          .text,
      address: textCtrl.getTextController(TextControllerStrings.location).text,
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
      type: eventState.eventType,
      requiredItems: textCtrl
          .getTextController(TextControllerStrings.eventRequiredItems)
          .text,
      image: state.activeEventRequestModel?.image ?? "",
      geoLocation: const [6.5244, 3.3792],
      city: "Lagos",
      country: "NG",
      postalCode: textCtrl
          .getTextController(TextControllerStrings.locationPostalCode)
          .text,
      amount: textCtrl.getTextController(TextControllerStrings.eventPrice).text,
      currency: eventState.eventCurrency,
    );
  }
}
