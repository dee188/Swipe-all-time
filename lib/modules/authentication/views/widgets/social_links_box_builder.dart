import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../../profile/views/components/account_widgets_exporter.dart';
import '../../../../core/utils/constants/string_constants.dart';
import '../../models/social_links_model.dart';
import '../../domain/view_model/social_links_provider.dart';
import 'know_other_sub_item_box.dart';
import 'profile_preview_header.dart';
import '../../domain/view_model/notifier/text_controllers.dart';

class SocialLinksBoxBuilder extends HookConsumerWidget {
  const SocialLinksBoxBuilder({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SocialLinkInfo socialLinksInfo = ref.watch(socialLinksProvider);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        ProfilePreviewSubHeader(
          label: "Social links",
        ),
        if (socialLinksInfo.updatedLinks?.isNotEmpty ?? false)
          CustomTextButton(
            text: "Save",
            color: ThemeColors.blueColor,
            onClick: () {
              ref
                  .read(
                    socialLinksProvider.notifier,
                  )
                  .initiateUpdate();
            },
          )
      ]),
      addVerticalSpacing(AppSpacing.small),
      AccountItemSessionBox(
          backgroundColor: context.isDarkMode ? context.buttonTextColor : null,
          boxPadding: const EdgeInsets.only(left: 15, right: 15, bottom: 20),
          children: [
            ...socialPlatforms.map(
              (label) => KnowOthersSubItemBox(
                height: 35,
                label: label,
                maxLines: 1,
                textController: ref
                    .read(textControllersProvider.notifier)
                    .getTextController(
                      label.toLowerCase(),
                    ),
                description: _getValue(
                  socialLinksInfo,
                  label,
                ),
                onChange: (val) {
                  ref
                      .read(
                        socialLinksProvider.notifier,
                      )
                      .updateLinkValue(
                        label: label,
                        newValue: val,
                      );
                },
              ).paddingOnly(top: 30),
            ),
          ]),
    ]);
  }

  String _getValue(SocialLinkInfo links, String label) {
    switch (label) {
      case "X":
        return links.twitter ?? "Not added yet.";
      case "Instagram":
        return links.instagram ?? "Not added yet.";
      case "Facebook":
        return links.facebook ?? "Not added yet.";
      case "Portfolio":
        return links.portfolio ?? "Not added yet.";
      default:
        return "";
    }
  }
}
