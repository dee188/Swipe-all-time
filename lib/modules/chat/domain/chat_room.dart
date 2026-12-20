import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/appwrite_service.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/audio_handler/audio_info_state.dart';
import 'package:swipe/core/audio_handler/audio_provider.dart';
import 'package:swipe/core/utils/constants/string_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/upload_provider.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler_impl.dart';
import 'package:swipe/modules/chat/data/model/user_data.dart' show UserData;
import 'package:swipe/modules/chat/domain/states/chat_room_state.dart';
import 'package:swipe/modules/conversations/data/models/all_models.dart';
import 'package:swipe/modules/home/views/status_and_likes/data/like_provider.dart';
import 'package:swipe/modules/matches/view_model/match_view_model.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/realtime/notifiers/all_realtime_notifers.dart';

final chatRoomProvider =
    StateNotifierProvider<ChatRoomNotifier, ChatRoomState>((ref) {
  final uiHandler = ref.read(authenticationUIHandlerProvider);
  return ChatRoomNotifier(ref, uiHandler);
});

class ChatRoomNotifier extends StateNotifier<ChatRoomState> {
  final Ref ref;
  final UIHandler uiHandler;

  ChatRoomNotifier(this.ref, this.uiHandler)
      : super(ChatRoomState(isLoading: false));

  void updateChatState(Map<String, dynamic> data) {
    final String? newShowTimeId = data.containsKey("currentShowTimeId")
        ? (data["currentShowTimeId"] == state.currentShowTimeId
            ? ""
            : data["currentShowTimeId"])
        : state.currentShowTimeId;

    state = state.copyWith(
      conversation: data["conversation"] as Conversation?,
      messages: data["messages"] as List<Message>?,
      isLoading: data["isLoading"] as bool?,
      pickedFile: data["pickedFile"] as XFile?,
      roomId: data["roomId"] as String?,
      currentUser: data["currentUser"] as UserData?,
      otherUser: data["otherUser"] as UserData?,
      scrollController: data["scrollController"] as ScrollController?,
      textController: data["textController"] as TextEditingController?,
      showDocumentPicker: data["showDocumentPicker"] as bool?,
      currentShowTimeId: newShowTimeId,
    );
  }

  Future<void> _ensureConversationId() async {
    if (state.roomId != null &&
        state.roomId!.isNotEmpty &&
        state.roomId != "-1") {
      return;
    }

    final me = ref.read(profileViewModelProvider).profileDetails?.id ?? '';
    final other = state.otherUser?.userId ?? state.otherUser?.id ?? "";
    if (other.isEmpty) return;

    final conv = await AppWriteServices.createOrGetConversation(
      userIds: [me, other],
      senderId: me,
    );

    if (conv != null) {
      updateChatState({
        "roomId": conv.id,
        "conversation": conv,
      });
    }
  }

  Future<void> getConversations() async {
    if (state.roomId == "-1") return;
    try {
      updateChatState({"isLoading": true});
      // (fetch list if needed)
    } catch (e) {
      log.d("Chat getConversations error: $e");
    } finally {
      updateChatState({"isLoading": false});
    }
  }

  void initiateChatRoom({required ScrollController scrollController}) {
    updateChatState({"scrollController": scrollController});
  }

  Future<void> pickFile({required bool isDocument}) async {
    final XFile? pickedFile = await uiHandler.pickCustomFile(
      isSingle: true,
      fileType: isDocument ? FileType.custom : FileType.media,
      extensions: isDocument ? docsExtensions : null,
    );
    if (pickedFile != null) {
      updateChatState({
        "pickedFile": pickedFile,
        "showDocumentPicker": false,
      });
    }
  }

  void handleRecording(String actionType) {
    final notifier = ref.read(audioPlayerProvider.notifier);
    switch (actionType) {
      case "start":
        notifier.startRecording();
        break;
      case "stop":
        notifier.stopRecording();
        break;
      case "pause":
        notifier.pauseRecording();
        break;
      case "resume":
        notifier.resumeRecording();
        break;
      default:
        log.d("Invalid action type");
    }
  }

  Future<void> handleSend() async {
    final audioState = ref.read(audioPlayerProvider);
    await _ensureConversationId();
    if (state.roomId == null || state.roomId == "-1") return;

    if (audioState.recordingState == RecordingState.recording) {
      await _sendAudioChat();
      return;
    }
    await _sendNormalChat();
  }

  Future<void> _sendAudioChat() async {
    try {
      final audioNotifier = ref.read(audioPlayerProvider.notifier);
      await audioNotifier.stopRecording();
      await Future.delayed(const Duration(milliseconds: 250));

      final audioState = ref.read(audioPlayerProvider);
      final audioPath = audioState.recordingPath;
      if (audioPath == null || audioPath.isEmpty) {
        ToastNotification.showSimpleNotification(
          title: "Recording not found. Please try again.",
        );
        return;
      }

      final file = File(audioPath);
      if (!file.existsSync()) {
        ToastNotification.showSimpleNotification(
          title: "Audio file missing.",
        );
        return;
      }

      log.i("🎤 Uploading chat audio: $audioPath");
      final upload = await ref.read(uploadProvider.notifier).uploadFile(
        files: [XFile(audioPath)],
        bucketId: ApiConstants.audioBucketId,
        audioFileName: "chat_msg",
      );

      if (upload == null || !upload.containsKey('\$id')) {
        ToastNotification.showSimpleNotification(
          title: "Failed to upload voice message.",
        );
        return;
      }

      final String fileId = upload['\$id'];
      final String attachmentUrl =
          'https://${ApiConstants.projectId}.appwrite.global/storage/buckets/${ApiConstants.audioBucketId}/files/$fileId/view?project=${ApiConstants.projectId}';

      final me = HiveStorage.userId.toString();
      await _ensureConversationId();
      if (state.roomId == null || state.roomId == "-1") return;

      final sent = await AppWriteServices.sendMessage(
        conversationId: state.roomId!,
        senderId: me,
        // text: '🎤 Voice message',
        text: '',
        kind: 'audio',
        attachmentUrl: attachmentUrl,
        attachmentType: 'audio/mpeg',
      );

      if (sent != null) {
        await HiveStorage.addOrUpdateMessage(state.roomId!, sent);

        log.i("✅ Voice message sent successfully");
      }

      await loadChats(me);
      scrollToBottom();
      ref.read(audioPlayerProvider.notifier).deleteRecentRecording();
    } catch (e, st) {
      log.e("⚠️ Error sending audio chat: $e\n$st");
      ToastNotification.showSimpleNotification(
        title: "Failed to send voice message.",
      );
    }
  }

  // Future<void> _sendAudioChat() async {
  //   try {
  //     final audioNotifier = ref.read(audioPlayerProvider.notifier);

  //     // ✅ 1️⃣ Stop recording FIRST (this updates the state)
  //     await audioNotifier.stopRecording();

  //     // Give the notifier a short moment to update state
  //     await Future.delayed(const Duration(milliseconds: 300));

  //     // ✅ 2️⃣ Re-read the *latest* state AFTER stopping
  //     final audioState = ref.read(audioPlayerProvider);
  //     final audioPath = audioState.recordingPath;

  //     if (audioPath == null || audioPath.isEmpty) {
  //       log.e("❌ No recording path found. Recording may not have completed.");
  //       ToastNotification.showSimpleNotification(
  //         title: "Please try recording again.",
  //       );
  //       return;
  //     }

  //     final file = File(audioPath);
  //     if (!file.existsSync()) {
  //       log.e("❌ Audio file does not exist at $audioPath");
  //       ToastNotification.showSimpleNotification(
  //         title: "The recorded file could not be found.",
  //       );
  //       return;
  //     }

  //     // ✅ 3️⃣ Upload file
  //     log.i("🎤 Uploading chat audio: $audioPath");
  //     final upload = await ref.read(uploadProvider.notifier).uploadFile(
  //       files: [XFile(audioPath)],
  //       bucketId: ApiConstants.audioBucketId,
  //       audioFileName: "chat_msg",
  //     );

  //     if (upload == null) {
  //       log.e("⚠️ Upload failed — no result returned.");
  //       ToastNotification.showSimpleNotification(
  //         title: "Could not send voice message. Please try again.",
  //       );
  //       return;
  //     }

  //     final String fileId = upload["\u0024id"];
  //     final String attachmentUrl = fileId;

  //     final me = HiveStorage.userId.toString();
  //     final other = state.otherUser;

  //     // Try fallback + short wait
  //     if (state.roomId == null || state.roomId == "-1") {
  //       await _ensureConversationId();
  //     }

  //     if (state.roomId == null || state.roomId == "-1") return;

  //     final sent = await AppWriteServices.sendMessage(
  //       conversationId: state.roomId!,
  //       senderId: me,
  //       text: '🎤 Voice message',
  //       kind: 'audio',
  //       attachmentUrl: attachmentUrl,
  //       attachmentType: 'audio/mpeg',
  //     );

  //     if (sent != null && sent.id.isNotEmpty) {
  //       await HiveStorage.addOrUpdateMessage(state.roomId!, sent);

  //       // 🔔 Notify recipient
  //       if (other?.deviceToken?.isNotEmpty ?? false) {
  //         await AppWriteServices.sendNotificationToOtherUser(
  //           notificationTitle:
  //               '${state.currentUser?.fullName ?? 'Someone'} sent you a voice message.',
  //           notificationBody: "🎧 Tap to listen.",
  //           deviceToken: other!.deviceToken!,
  //         );
  //       }

  //       log.i("✅ Voice message sent successfully");
  //     } else {
  //       log.e("⚠️ Message send failed: No ID returned from AppWrite");
  //     }

  //     // ✅ 5️⃣ Refresh + Scroll
  //     await loadChats(me);
  //     scrollToBottom();

  //     // ✅ 6️⃣ Cleanup
  //     ref.read(audioPlayerProvider.notifier).deleteRecentRecording();
  //   } catch (e, st) {
  //     log.e("⚠️ Error in _sendAudioChat: $e\n$st");
  //     ToastNotification.showSimpleNotification(
  //       title: "Failed to send voice message.",
  //     );
  //   }
  // }

  Future<void> _sendNormalChat() async {
    final messageText = state.textController?.text.trim() ?? '';
    if (messageText.isEmpty) return;

    state.textController?.clear();

    final me = HiveStorage.userId.toString();
    // final other = state.otherUser; // Unused

    if (state.roomId == null || state.roomId == "-1") {
      await _ensureConversationId();
    }
    if (state.roomId == null || state.roomId == "-1") return;

    final sent = await AppWriteServices.sendMessage(
      conversationId: state.roomId!,
      senderId: me,
      text: messageText,
      kind: 'text',
    );

    if (sent != null && sent.id.isNotEmpty) {
      await HiveStorage.addOrUpdateMessage(state.roomId!, sent);
    }

    await loadChats(me);
    scrollToBottom();
  }

  Future<void> preInitializeRoom({
    required Conversation conversation,
    required UserData currentUser,
    required UserData otherUser,
  }) async {
    final textCtrl = TextEditingController();

    updateChatState({
      "textController": textCtrl,
      "currentUser": currentUser,
      "otherUser": otherUser,
      "conversation": conversation,
      "roomId": conversation.id,
      "scrollController": ScrollController(),
    });

    // 🔄 Load cached messages instantly
    final cached = await HiveStorage.getCachedMessages(conversation.id);
    if (cached.isNotEmpty) {
      updateChatState({"messages": cached});
    }

    // Fetch from network after a short delay
    Future.microtask(() async {
      await loadChats(currentUser.userId ?? '');
    });
  }

  void scrollToBottom({bool animated = true}) {
    final ctrl = state.scrollController;
    if (ctrl == null || !ctrl.hasClients) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final position = ctrl.position.maxScrollExtent;
      if (animated) {
        ctrl.animateTo(
          position,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      } else {
        ctrl.jumpTo(position);
      }
    });
  }

  Future<void> loadChats(String userId) async {
    if (state.roomId == null || state.roomId == "-1") {
      await _ensureConversationId();
    }
    if (state.roomId == null || state.roomId == "-1") return;

    final convoId = state.roomId!;

    try {
      // 1️⃣ Load cached first
      final cached = await HiveStorage.getCachedMessages(convoId);
      if (cached.isNotEmpty) {
        updateChatState({"messages": cached});
        ref.read(messagesProvider.notifier).mergeAll(cached);
      }

      // 2️⃣ Fetch from Appwrite
      final fetched = await AppWriteServices.getConversationMessages(
        convoId,
        newestFirst: false,
        limit: 100,
      );

      // 3️⃣ Merge + cache
      final merged = await HiveStorage.mergeMessages(convoId, fetched);
      ref.read(messagesProvider.notifier).mergeAll(merged);

      // 4️⃣ Update UI
      updateChatState({"messages": merged});
    } catch (e, st) {
      log.e("❌ load chats failed: $e\n$st");
    }
  }

  void handleChatMore(
    BuildContext context, {
    String? type,
    String? matchId,
    String? reportedId,
  }) async {
    switch (type ?? "") {
      // 🧾 REPORT USER
      case "Report":
        showSwipeBottomSheet(
          context,
          showCloseIcon: true,
          canDismiss: true,
          child: Consumer(
            builder: (context, ref, _) {
              final isReporting =
                  ref.watch(matchesViewModelProvider).isReportingUser;
              final notifier = ref.read(matchesViewModelProvider.notifier);
              return ChatReportBox(
                isLoading: isReporting,
                onReportSelected: (reason) async {
                  if (reportedId!.isEmpty || matchId!.isEmpty) {
                    log.e(
                      "⚠️ Cannot process report: reportedId=[$reportedId]",
                    );
                    ToastNotification.showSimpleNotification(
                      title: "Unable to process report.",
                    );
                    return;
                  }

                  log.i("📝 Reporting user with reportedId: $reportedId");

                  await notifier.reportUser(
                    reportedId: reportedId,
                    matchId: matchId,
                    reason: reason,
                  );

                  // ✅ Close sheet once done and loader stops
                  if (context.mounted) Get.back();
                },
              );
            },
          ),
        );
        break;

      case 'Unmatch':
        ref.read(likeProvider.notifier).handleLike(action: "unLike");
        break;

      // 👤 VIEW PROFILE (unchanged)
      case "View Profile":
        try {
          final otherUserId = state.otherUser?.userId?.toString() ?? '';
          if (otherUserId.isEmpty) {
            log.e("No userId found for other user");
            ToastNotification.showSimpleNotification(
              title: "Unable to load user profile.",
            );
            return;
          }

          HelperFunctions.showPageLoader(context);
          final success = await ref
              .read(profileViewModelProvider.notifier)
              .fetchOtherProfile(userId: otherUserId);

          Get.close(1);

          if (success) {
            Get.toNamed(
              Routes.userDetailsScreen,
              arguments: {"userId": otherUserId},
            );
          } else {
            ToastNotification.showSimpleNotification(
              title: "Failed to fetch user profile.",
            );
          }
        } catch (e, st) {
          Get.close(1);
          log.e("handleChatMore(View Profile) failed: $e\n$st");
          ToastNotification.showSimpleNotification(
            title: "Something went wrong loading profile.",
          );
        }
        break;

      default:
        log.d("Unknown action type: $type");
        break;
    }
  }

  Future<void> createDefaultChat({required String userId}) async {
    final me = HiveStorage.userId.toString();

    final conv = await AppWriteServices.createOrGetConversation(
      userIds: [me, userId],
      senderId: me,
    );

    if (conv == null) return;

    updateChatState({"roomId": conv.id, "conversation": conv});

    final sent = await AppWriteServices.sendMessage(
      conversationId: conv.id,
      senderId: me,
      text: 'match created',
      kind: 'system',
    );

    if (sent != null && sent.id.isNotEmpty) {
      // Notification handled by AppWriteServices.sendMessage
    }

    await loadChats(me);
  }
}

class ChatReportBox extends StatelessWidget {
  final Function(String reason)? onReportSelected;
  final bool isLoading;

  const ChatReportBox({
    super.key,
    this.onReportSelected,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final reportReasons = const [
      "I’m not interested",
      "Profile is fake, spam, or a scam",
      "Inappropriate content",
      "This person is underage",
      "Offline behaviour",
      "Someone is in danger",
    ];

    return Stack(
      alignment: Alignment.center,
      children: [
        Opacity(
          opacity: isLoading ? 0.4 : 1,
          child: AbsorbPointer(
            absorbing: isLoading,
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  15.verticalSpace,
                  CustomText(
                    text: "Report Notice",
                    size: context.isTablet ? 24.sp : 32.sp,
                    weight: FontWeight.w500,
                  ),
                  20.verticalSpace,
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      color: context.whiteColor,
                    ),
                    child: Column(
                      children: reportReasons
                          .map(
                            (reason) => Column(
                              children: [
                                ReportBox(
                                  label: reason,
                                  onTapped: () =>
                                      onReportSelected?.call(reason),
                                ),
                                const CustomDivider(),
                              ],
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  20.verticalSpace,
                ],
              ),
            ),
          ),
        ),

        // 🟣 Loader Overlay
        if (isLoading)
          Container(
            color: Colors.black.withValues(alpha: .3),
            alignment: Alignment.center,
            child: RotatingImageLoader(
              imagePath: AppImage.loader,
              size: 50.sp,
            ),
          ),
      ],
    );
  }
}

class ReportBox extends StatelessWidget {
  final String label;
  final Function()? onTapped;
  const ReportBox({super.key, required this.label, this.onTapped});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTapped,
      child: Container(
        height: 50,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: CustomText(
          text: label,
          fontFamily: "Lato",
          size: 16.sp,
          color: context.textBlackColor,
          weight: FontWeight.w500,
        ),
      ),
    );
  }
}
