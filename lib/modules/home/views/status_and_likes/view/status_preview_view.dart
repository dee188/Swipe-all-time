import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/chat/domain/stories_vm.dart';
import 'package:swipe/modules/home/views/status_and_likes/data/status_provider.dart';
import 'package:swipe/modules/home/data/view_model/media_controller.dart';

class StatusPreviewScreen extends ConsumerWidget {
  const StatusPreviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusState = ref.watch(statusProvider);
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: context.backgroundColor,
        title: CustomText(
          text: "Create Status",
          size: 20,
          fontFamily: "Lato",
          weight: FontWeight.w500,
        ),
      ),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: Image.file(
                statusState.imageFile!,
                height: context.deviceHeight * .35,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            24.verticalSpace,
            CustomLabelTextField(
              hintText: "Add Caption",
              radius: 8,
              fillColor: context.whiteColor,
              noMaxLine: true,
              textCtrl:
                  ref.read(textControllersProvider.notifier).getTextController(
                        TextControllerStrings.statusCaption,
                      ),
            ),
            30.verticalSpace,
            SwipeButton(
              width: 200,
              text: "Upload Status",
              loading: ref.watch(storiesViewModelProvider).isPosting,
              onClick: () {
                ref.read(statusProvider.notifier).createStatus(
                      context,
                      MediaType.photo,
                    );
              },
            ),
          ],
        ),
      ),
    );
  }
}
