import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_editor_plus/image_editor_plus.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/constants/string_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/upload_provider.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler_impl.dart';
import 'package:swipe/modules/chat/domain/states/stories_state.dart';
import 'package:swipe/modules/chat/domain/stories_vm.dart';
import 'package:swipe/modules/home/data/model/matched_story_res.dart';
import 'package:swipe/modules/home/data/model/my_story_res.dart';
import 'package:swipe/modules/home/data/view_model/media_controller.dart';
import 'package:swipe/modules/home/views/status_and_likes/widget/status_widget_exporter.dart';
import 'package:wechat_camera_picker/wechat_camera_picker.dart';

/// Riverpod provider for handling the status creation flow (UI logic only)
final statusProvider =
    StateNotifierProvider<StatusNotifier, StoriesState>((ref) {
  final uiHandler = ref.read(authenticationUIHandlerProvider);
  return StatusNotifier(uiHandler, ref);
});

class StatusNotifier extends StateNotifier<StoriesState> {
  final UIHandler authUIHandler;
  final Ref ref;

  StatusNotifier(this.authUIHandler, this.ref) : super(StoriesState());

  // ───────────────────────── STATE UPDATERS ─────────────────────────
  void updateStatus(Map<String, dynamic> data) {
    state = state.copyWith(
      backgroundColor: data["backgroundColor"] ?? state.backgroundColor,
      message: data["message"] ?? state.message,
      activeStory: data["activeStory"] ?? state.activeStory,
      activeBgColorIndex:
          data["activeBgColorIndex"] ?? state.activeBgColorIndex,
    );
  }

  void updateMyStories(List<StoryInfo> stories) {
    state = state.copyWith(myStories: stories);
  }

  void updateStories(List<StoryInfo> stories) {
    state = state.copyWith(stories: stories);
  }

  void changeBackgroundColor() {
    int currentIndex = state.activeBgColorIndex;
    if (currentIndex == statusBackgroundColors.length - 1) {
      updateStatus({
        "backgroundColor": statusBackgroundColors[0],
        "activeBgColorIndex": 0,
      });
    } else {
      ++currentIndex;
      updateStatus({
        "backgroundColor": statusBackgroundColors[currentIndex],
        "activeBgColorIndex": currentIndex,
      });
      log.d(":::Background color index: $currentIndex");
    }
  }

  // ───────────────────────── IMAGE PICKING & EDITING ─────────────────────────
  void openCamera(BuildContext context) async {
    AssetEntity? response = await HelperFunctions.openCameraRecord(context);
    File? file = await response?.file;
    if (GetUtils.isImage(file!.path)) {
      if (context.mounted) {
        processSelectedImage(context, file: file);
      }
    }
  }

  Future<void> processSelectedImage(BuildContext context, {File? file}) async {
    final Uint8List? editedImage = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImageEditor(
          image: file!.readAsBytesSync(),
        ),
      ),
    );

    state = state.copyWith(
      imageFile: await HelperFunctions.uint8ListToFile(editedImage),
      statusType: "image",
    );

    ref.read(textControllersProvider.notifier).initializeTextController([
      TextControllerStrings.statusCaption,
    ]);

    Get.toNamed(Routes.statusPreviewScreen);
  }

  // ───────────────────────── CREATE STORY (UPLOAD + POST) ─────────────────────────
  Future<void> createStatus(
    BuildContext context,
    MediaType type,
  ) async {
    try {
      HelperFunctions.showPageLoader(context);
      final String? compressedImage =
          await authUIHandler.compressImageInIsolate(state.imageFile!.path);

      final filePath = state.imageFile!.path;
      final file = File(filePath);
      if (!file.existsSync()) {
        ToastNotification.showSimpleNotification(
          title: "Selected image not found. Please reselect an image.",
        );
      }

      final xFiles = [XFile(file.absolute.path)];
      if (compressedImage == null) return;

      final uploadedFileInfo =
          await ref.read(uploadProvider.notifier).uploadToAppWrite(
                files: xFiles,
                bucketId: ApiConstants.storiesBucketId,
              );
      log.d(':::: Uploaded file ID 5 $uploadedFileInfo');
      if (uploadedFileInfo == null || uploadedFileInfo.isEmpty) {
        ToastNotification.showSimpleNotification(
          title: "Failed to upload event banner. Please try again.",
        );
        return;
      }
      final String fileId = uploadedFileInfo["\u0024id"];
      log.d(':::: Uploaded file ID: $fileId');
      // Post story using new ViewModel
      await ref.read(storiesViewModelProvider.notifier).postStories(
            mediaType: type, // 'text' or 'photo'
            caption: ref
                .read(textControllersProvider.notifier)
                .getTextController(TextControllerStrings.statusCaption)
                .text
                .trim(),
            mediaId: fileId,
          );

      Get.close(1);
      Get.offNamedUntil(
        Routes.myStoryScreen,
        ModalRoute.withName(Routes.dashboardScreen),
      );
    } catch (e) {
      log.e("Error creating status: $e");
      ToastNotification.showSimpleNotification(
        title: "Failed to create status",
      );
    } finally {
      Get.close(1);
    }
  }

  // ───────────────────────── VIEWERS SHEET ─────────────────────────
  void openViewersSheet(BuildContext context, StoryInfo storyInfo) {
    showSwipeBottomSheet(
      context,
      canDismiss: true,
      showCloseIcon: true,
      topLeftChild: buildViewersTopLeft(
        context,
        count: storyInfo.viewCount.toString(),
      ),
      child: MyViewersBox(storyInfo: storyInfo),
    );
  }

  // ───────────────────────── DELETE STORY ─────────────────────────
  Future<void> deleteStory(String storyId) async {
    try {
      final myStories = state.myStories ?? [];
      myStories.removeWhere((story) => story.storyId == storyId);
      state = state.copyWith(myStories: myStories);

      await ref.read(storiesViewModelProvider.notifier).deleteStories(
            storyId: storyId,
          );

      ToastNotification.showSimpleNotification(title: "Story deleted");
    } catch (e, stackTrace) {
      log.e("Error deleting story: $e", stackTrace: stackTrace);
    }
  }

  // ───────────────────────── VIEW STORY ─────────────────────────
  Future<void> viewStory(MatchStoryInfo storyInfo) async {
    try {
      final userId = HiveStorage.userId.toString();
      await ref
          .read(storiesViewModelProvider.notifier)
          .viewStory(storyId: storyInfo.storyId!, userId: userId);
    } catch (e, stackTrace) {
      log.e("Error viewing story: $e", stackTrace: stackTrace);
    }
  }

  Future<void> addViewers(StoryInfo storyInfo) async {
    try {
      final userId = HiveStorage.userId.toString();
      await ref
          .read(storiesViewModelProvider.notifier)
          .viewStory(storyId: storyInfo.storyId!, userId: userId);
    } catch (e, stackTrace) {
      log.e("Error viewing story: $e", stackTrace: stackTrace);
    }
  }

  // ───────────────────────── FETCH VIEWERS ─────────────────────────
  Future<void> getStoryViewers(StoryInfo storyInfo) async {
    try {
      await ref
          .read(storiesViewModelProvider.notifier)
          .getViewers(storyId: storyInfo.storyId!);
    } catch (e, stackTrace) {
      log.e("Error fetching story viewers: $e", stackTrace: stackTrace);
    }
  }
}
