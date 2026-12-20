import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/interest_selector_builder.dart';
import 'package:swipe/modules/authentication/views/widgets/profile_preview_header.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/account_main/data/get_requests/providers/settings_get_preference_provider.dart';
import 'package:swipe/modules/profile/views/components/account_widgets_exporter.dart';
import 'package:swipe/modules/profile/views/widgets/notification_item_box.dart';

class PreviewInterestSectionBuilder extends HookConsumerWidget {
  const PreviewInterestSectionBuilder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileViewModelProvider);
    final preferenceInfo = ref.watch(settingsPreferenceProvider);

    final userProfileModel = profileState.userProfileModel;
    final userProfile = (userProfileModel?.data?.isNotEmpty ?? false)
        ? userProfileModel!.data!.first
        : null;

    final interests = useState<List<String>>(
      userProfile?.interests?.toList() ??
          (preferenceInfo.interests ?? const <String>[]),
    );
    final communicationStyles = useState<List<String>>(
      userProfile?.communicationStyle?.toList() ??
          (preferenceInfo.communicationStyle ?? const <String>[]),
    );

    useEffect(() {
      final newInterests = userProfile?.interests ??
          preferenceInfo.interests ??
          const <String>[];
      if (!listEquals(interests.value, newInterests)) {
        interests.value = List<String>.from(newInterests);
      }

      final newComms = userProfile?.communicationStyle ??
          preferenceInfo.communicationStyle ??
          const <String>[];
      if (!listEquals(communicationStyles.value, newComms)) {
        communicationStyles.value = List<String>.from(newComms);
      }
      return null;
    }, [userProfileModel, preferenceInfo]);

    String displayOrNotSet(List<String> items) {
      if (items.isEmpty) return "Not set";
      return items.join(", ");
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ProfilePreviewSubHeader(label: "Interest"),
        addVerticalSpacing(AppSpacing.medium),
        AccountItemSessionBox(
          backgroundColor: context.isDarkMode ? context.buttonTextColor : null,
          children: [
            NotificationItemBox(
              label: "Interests",
              maxLines: 2,
              isArrow: true,
              description: displayOrNotSet(interests.value),
              onTapped: () => openInterestsBottomSheet(
                context,
                child: const InterestsBottomSheet(),
              ),
            ),
          ],
        ),
        addVerticalSpacing(AppSpacing.medium),
        AccountItemSessionBox(
          backgroundColor: context.isDarkMode ? context.buttonTextColor : null,
          children: [
            NotificationItemBox(
              label: "Communication Style",
              isArrow: true,
              description: displayOrNotSet(communicationStyles.value),
              onTapped: () => openInterestsBottomSheet(
                context,
                child: const CommunicationStyleBottomSheet(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

Future<void> openInterestsBottomSheet(
  BuildContext context, {
  required Widget child,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: false,
    backgroundColor: Colors.transparent,
    builder: (_) => child,
  );
}
