import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/events/presentation/event_main/view_model/search_provider.dart';

import 'spacer.dart';

class SwipeSearchBox extends ConsumerWidget {
  final VoidCallback? onBoxClicked;
  final TextEditingController? textCtrl;
  final bool showFilter;
  final Function(String)? onChanged;
  const SwipeSearchBox({
    super.key,
    this.onBoxClicked,
    this.textCtrl,
    this.onChanged,
    this.showFilter = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onBoxClicked,
      child: Container(
        height: context.isSmallDevice ? 45 : 56,
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: 20,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: context.pictureBoxColor,
        ),
        child: Row(children: [
          IconBuilder(
            iconPath: AppImage.searchIcon,
            size: HelperFunctions.isTabletDevice(context) ? 15 : 10,
          ),
          addHorizontalSpacing(AppSpacing.small),
          Expanded(
            child: TextField(
              controller: textCtrl,
              cursorColor: context.blackColor,
              enabled: onBoxClicked == null,
              style: GoogleFonts.lato(
                color: context.blackColor,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: "Search",
                hintStyle: GoogleFonts.lato(
                  color: context.ashColor,
                ),
                border: InputBorder.none,
              ),
              onChanged: onChanged,
            ),
          ),
          addHorizontalSpacing(AppSpacing.small),
          if (showFilter)
            IconBuilder(
              iconPath: AppImage.preferenceIcon,
              size: HelperFunctions.isTabletDevice(context) ? 14 : 10,
              onTapped: () {
                ref
                    .read(searchProvider.notifier)
                    .openSearchFilterBottomSheet(context);
              },
            ),
        ]),
      ),
    );
  }
}
