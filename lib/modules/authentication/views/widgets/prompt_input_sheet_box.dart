import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/core/utils/constants/string_constants.dart';
import 'package:swipe/model/profile/prompt_box_model.dart';
import 'package:swipe/modules/authentication/domain/view_model/prompt_provider.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/prompt_update_provider.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler_impl.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/authentication/views/widgets/know_other_sub_item_box.dart';

// All necessary imports are assumed...

class PromptItemsBottomSheetBox extends ConsumerWidget {
  final String label;

  const PromptItemsBottomSheetBox({super.key, required this.label});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authViewModelProvider);
    final promptState = ref.watch(promptUpdateProvider);
    final promptNotifier = ref.read(promptUpdateProvider.notifier);
    final uiHandler = ref.read(authenticationUIHandlerProvider);

    final List<String> items = profileKnowOthers[label] ?? [];

    return GestureDetector(
      onTap: uiHandler.hideKeyboard,
      child: Stack(
        children: [
          Container(
            color: Colors.transparent,
            constraints: BoxConstraints(
              maxHeight: context.deviceHeight * .6,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  addVerticalSpacing(20),
                  CustomText(
                    fontFamily: "Lato",
                    text: label,
                    size:
                        HelperFunctions.isTabletDevice(context) ? 16.sp : 24.sp,
                    letterSpacing: -.5,
                    weight: FontWeight.w700,
                    color: context.textBlackColor,
                  ),
                  Row(
                    children: [
                      CustomText(
                        text: 'NOTE: ',
                        color: const Color(0xFFFF3B30),
                      ),
                      addHorizontalSpacing(3),
                      CustomText(
                        text: 'You may answer only one prompt in this section.',
                        color: context.ashColor,
                      ),
                    ],
                  ),
                  addVerticalSpacing(10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: context.whiteColor,
                    ),
                    child: Column(
                      children: List.generate(items.length, (index) {
                        final question = items[index];

                        final promptDoc =
                            ref.read(promptsProvider.notifier).getPromptInfo(
                                  question: question,
                                  section: label,
                                );

                        final String fetchedAnswer =
                            promptDoc?.promptAnswer?.trim() ?? '';
                        final String? promptId = promptDoc?.id;

                        final localPrompt = promptState.firstWhere(
                          (p) =>
                              p.promptQuestion == question &&
                              p.section == label,
                          orElse: () => PromptBoxModel(
                            section: label,
                            promptQuestion: question,
                            promptAnswer: '',
                            promptId: promptId,
                          ),
                        );

                        final String finalPrefill =
                            localPrompt.promptAnswer?.isNotEmpty ?? false
                                ? localPrompt.promptAnswer!
                                : fetchedAnswer;

                        return KnowOthersSubItemBox(
                          label: question,
                          toPreFill: finalPrefill.isNotEmpty,
                          description: finalPrefill,
                          onChange: (val) {
                            promptNotifier.updatePromptBox(
                              section: label,
                              promptQuestion: question,
                              promptAnswer: val,
                              promptId: promptId,
                            );
                          },
                        );
                      }),
                    ),
                  ),
                  addVerticalSpacing(60),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 15,
            left: 16,
            right: 16,
            child: promptState.isNotEmpty
                ? Center(
                    child: SwipeButton(
                      width: 200,
                      text: "Save Changes",
                      textColor: context.whiteColor,
                      loading: authState.isCreatingPrompt ||
                          authState.isUpdatingPrompt,
                      onClick: () {
                        promptNotifier.savePromptUpdate(context);
                      },
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
