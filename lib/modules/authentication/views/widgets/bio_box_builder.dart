import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/data/state/profile_user_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';

class BioBuilderBox extends HookConsumerWidget {
  final bool fromProfilePreview;
  final String description;
  const BioBuilderBox({
    super.key,
    this.fromProfilePreview = false,
    required this.description,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final UserProfileState userState = ref.watch(profileNotifierProvider);

    log.d(":::: from the preference end::: ${userState.bio}");
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: "Bio",
          color: context.textBlackColor,
          fontFamily: fromProfilePreview ? "Lato" : "Lato",
          size: HelperFunctions.isTabletDevice(context) ? 12.sp : 16.sp,
          weight: fromProfilePreview ? FontWeight.w500 : FontWeight.w500,
        ),
        addVerticalSpacing(10),
        GestureDetector(
          onTap: () {
            if (fromProfilePreview) return;
            final bioCtrl = ref
                .read(textControllersProvider.notifier)
                .getTextController(TextControllerStrings.bio);

            if (bioCtrl.text.isNotEmpty && description.isNotEmpty) {
              bioCtrl.text = description;
            }
            ref.read(profileNotifierProvider.notifier).showBioBottomSheet();
          },
          child: Container(
            padding: EdgeInsets.all(15.sp),
            constraints: BoxConstraints(minHeight: 50.h),
            width: 1.sw,
            decoration: BoxDecoration(
              color: context.whiteColor,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomText(
                        text: "Brief Details about yourself",
                        color: fromProfilePreview
                            ? context.blackColor
                            : context.textBlackColor,
                        size: HelperFunctions.isTabletDevice(context) ? 12 : 16,
                        weight: fromProfilePreview
                            ? FontWeight.w500
                            : FontWeight.w600,
                        fontFamily: "Lato",
                      ),
                      if ((userState.bio != null &&
                              userState.bio!.isNotEmpty) ||
                          description.isNotEmpty) ...[
                        addVerticalSpacing(5),
                        CustomText(
                          text: userState.bio ?? description,
                          color: fromProfilePreview
                              ? context.ashColor
                              : context.blackColor,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                addHorizontalSpacing(10),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: context.textGreyColor,
                  size: 18.sp,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
