// ignore_for_file: unused_local_variable

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/model/profile/prompt_box_model.dart';
import 'package:swipe/modules/authentication/domain/view_model/prompt_provider.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';

final promptUpdateProvider =
    StateNotifierProvider<PromptUpdateNotifier, List<PromptBoxModel>>(
  (ref) => PromptUpdateNotifier(ref),
);

class PromptUpdateNotifier extends StateNotifier<List<PromptBoxModel>> {
  final Ref ref;

  PromptUpdateNotifier(this.ref) : super([]);

  void updatePromptBox({
    required String section,
    required String promptQuestion,
    String? promptAnswer,
    String? promptId,
  }) {
    final currentPrompts = List<PromptBoxModel>.from(state);

    if (promptAnswer == null || promptAnswer.trim().isEmpty) {
      removePromptBox(promptQuestion);
      return;
    }

    final index =
        currentPrompts.indexWhere((p) => p.promptQuestion == promptQuestion);

    final updated = PromptBoxModel(
      section: section,
      promptQuestion: promptQuestion,
      promptAnswer: promptAnswer.trim(),
      userId: HiveStorage.userId,
      promptId: promptId,
    );

    if (index != -1) {
      currentPrompts[index] = updated;
    } else {
      currentPrompts.add(updated);
    }

    state = currentPrompts;
  }

  void removePromptBox(String promptQuestion) {
    final updatedList =
        state.where((p) => p.promptQuestion != promptQuestion).toList();
    state = updatedList;
  }

  /// Split prompts into ones to create or update based on whether an answer exists remotely.
  (List<Map<String, dynamic>>, List<Map<String, dynamic>>) promptToJson() {
    final toBeCreated = <Map<String, dynamic>>[];
    final toBeUpdated = <Map<String, dynamic>>[];

    for (final prompt in state) {
      final existingPrompt = ref.read(promptsProvider.notifier).getPromptInfo(
            question: prompt.promptQuestion,
            section: prompt.section,
          );

      final hasExistingAnswer = existingPrompt != null &&
          (existingPrompt.promptAnswer?.isNotEmpty ?? false);

      final promptData = {
        "userId": HiveStorage.userId,
        "promptQuestion": prompt.promptQuestion,
        "promptAnswer": prompt.promptAnswer,
      };

      if (hasExistingAnswer && existingPrompt.id != null) {
        toBeUpdated.add({
          ...promptData,
          "promptId": existingPrompt.id,
        });
      } else {
        toBeCreated.add({
          ...promptData,
          "section": prompt.section,
        });
      }
    }

    return (toBeCreated, toBeUpdated);
  }

  // Future<void> savePromptUpdate(BuildContext context) async {
  //   final (createList, updateList) = promptToJson();
  //   final notifier = ref.read(authViewModelProvider.notifier);

  //   // Create new prompts
  //   for (final prompt in createList) {
  //     final section = prompt['section'] ?? '';
  //     final question = prompt['promptQuestion'] ?? '';
  //     final answer = prompt['promptAnswer'] ?? '';

  //     if (context.mounted) {
  //       log.d("Creating Prompt: $question");
  //       final res = await notifier.createPrompt(
  //         context,
  //         section: section,
  //         question: question,
  //         answer: answer,
  //       );
  //       if (res == true) {
  //         Get.close(1);
  //       }
  //       if (context.mounted) {
  //         ToastNotification.showSimpleNotification(
  //           title: 'Prompt created successfully',
  //         );
  //       }
  //     }
  //   }

  //   // Update existing prompts
  //   for (final prompt in updateList) {
  //     final promptId = prompt['promptId'] ?? '';
  //     final question = prompt['promptQuestion'] ?? '';
  //     final answer = prompt['promptAnswer'] ?? '';

  //     if (context.mounted) {
  //       log.d("Updating Prompt ID: $promptId");
  //       final res = await notifier.updatePrompt(
  //         context,
  //         promptId: promptId,
  //         question: question,
  //         answer: answer,
  //       );
  //       if (res == true) {
  //         Get.close(1);
  //       }
  //       if (context.mounted) {
  //         ToastNotification.showSimpleNotification(
  //           title: 'Prompt updated successfully',
  //         );
  //       }
  //     }
  //   }
  // }
  Future<void> savePromptUpdate(BuildContext context) async {
    final (createList, updateList) = promptToJson();
    final notifier = ref.read(authViewModelProvider.notifier);

    bool createdAny = false;
    bool updatedAny = false;

    // 🟢 Create new prompts
    for (final prompt in createList) {
      final section = prompt['section'] ?? '';
      final question = prompt['promptQuestion'] ?? '';
      final answer = prompt['promptAnswer'] ?? '';

      if (context.mounted) {
        log.d("Creating Prompt: $question");
        final res = await notifier.createPrompt(
          context,
          section: section,
          question: question,
          answer: answer,
        );
        if (res == true) createdAny = true;
      }
    }

    // 🟣 Update existing prompts
    for (final prompt in updateList) {
      final promptId = prompt['promptId'] ?? '';
      final question = prompt['promptQuestion'] ?? '';
      final answer = prompt['promptAnswer'] ?? '';

      if (context.mounted) {
        log.d("Updating Prompt ID: $promptId");
        final res = await notifier.updatePrompt(
          context,
          promptId: promptId,
          question: question,
          answer: answer,
        );
        if (res == true) updatedAny = true;
      }
    }

    // ✅ Single success message after all operations
    if (context.mounted) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (createdAny && updatedAny) {
          ToastNotification.showSimpleNotification(
            title: 'Prompts updated and created successfully',
          );
        } else if (createdAny) {
          ToastNotification.showSimpleNotification(
            title: 'Prompt(s) created successfully',
          );
        } else if (updatedAny) {
          ToastNotification.showSimpleNotification(
            title: 'Prompt(s) updated successfully',
          );
        }
      });
    }

    // ✅ Close only the modal, not the page
    if (context.mounted) {
      final overlayOpen =
          (Get.isDialogOpen == true) || (Get.isBottomSheetOpen == true);
      if (overlayOpen) Get.back();
    }
  }
}
