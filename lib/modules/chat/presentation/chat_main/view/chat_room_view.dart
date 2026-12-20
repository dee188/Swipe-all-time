// ChatRoomView (tap + hold + swipe-cancel + waveform + timer)
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/appwrite_service.dart';
import 'package:swipe/core/audio_handler/audio_info_state.dart';
import 'package:swipe/core/audio_handler/audio_provider.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/chat/domain/chat_room.dart';
import 'package:swipe/modules/chat/domain/states/presence_state.dart';
import 'package:swipe/modules/chat/presentation/chat_main/widget/chat_room_text_field_box.dart';
import 'package:swipe/modules/chat/presentation/chat_main/widget/message_conversation_builder.dart';
import 'package:swipe/modules/conversations/data/models/all_models.dart';
import 'package:swipe/modules/matches/view_model/match_view_model.dart';
import 'package:swipe/modules/realtime/notifiers/all_realtime_notifers.dart'
    hide presenceProvider;
import 'package:swipe/modules/realtime/notifiers/realtime_controller.dart';

class ChatRoomView extends HookConsumerWidget {
  const ChatRoomView({super.key});

  String timeago(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatRoomState = ref.watch(chatRoomProvider);
    final chatNotifier = ref.read(chatRoomProvider.notifier);
    final matchState = ref.watch(matchesViewModelProvider);

    final otherUser = chatRoomState.otherUser;
    final conversationId = chatRoomState.roomId ?? '';
    final myId = HiveStorage.userId.toString();
    final otherId = otherUser?.id?.toString() ?? '';

    final audioState = ref.watch(audioPlayerProvider);
    final isRecording = audioState.recordingState == RecordingState.recording;

    // ⏱️ Recording timer
    final recordingDuration = useState(0);
    Timer? timer;

    useEffect(() {
      if (isRecording) {
        recordingDuration.value = 0;
        timer?.cancel();
        timer = Timer.periodic(const Duration(seconds: 1), (_) {
          recordingDuration.value++;
        });
      } else {
        timer?.cancel();
      }
      return timer?.cancel;
    }, [isRecording]);

    // ----------------------------
    // PRESENCE + REALTIME
    // ----------------------------
    useEffect(() {
      bool isMounted = true;
      Future.microtask(() async {
        if (myId.isNotEmpty && conversationId.isNotEmpty) {
          await AppWriteServices.presenceOn(
            myUserId: myId,
            conversationId: conversationId,
          );
        }

        final sub =
            AppWriteRealtimeController.subscribeToRealtime().listen((event) {
          final payload = event.payload;
          if ((!context.mounted) || !isMounted) return;
          if (payload['conversationId'] == conversationId) {
            final message = Message.fromJson(payload);
            if (context.mounted) {
              ref.read(messagesProvider.notifier).addOrUpdate(message);
              HiveStorage.addOrUpdateMessage(conversationId, message);
              chatNotifier.scrollToBottom();
            }
          }
        });

        return () async {
          isMounted = false;
          await sub.cancel();
          await AppWriteServices.presenceOff(myUserId: myId, markOffline: true);
        };
      });
      return null;
    }, [conversationId, myId, otherId]);

    // ----------------------------
    // REFRESH
    // ----------------------------
    Future<void> refresh() async {
      final cid = chatRoomState.roomId;
      if (cid == null || cid.isEmpty || cid == "-1") return;
      await ref.read(matchesViewModelProvider.notifier).fetchMessages(
            userId: HiveStorage.userId.toString(),
            conversationId: cid,
          );
    }

    // ----------------------------
    // PROFILE FETCH
    // ----------------------------
    final profileFuture = useMemoized(
      () => otherId.isNotEmpty
          ? AppWriteServices.getUserProfileByUserId(otherId)
          : Future.value(null),
      [otherId],
    );
    final profileSnapshot = useFuture(profileFuture);
    final profileData = profileSnapshot.data;

    final displayName = profileData?['name'] ??
        profileData?['username'] ??
        otherUser?.fullName ??
        'Unknown';
    final profileImageId =
        profileData?['profileImg'] ?? otherUser?.profileImg ?? '';

    // ----------------------------
    // UI
    // ----------------------------

    // 👇 show loader side effect
    if (matchState.isReportingUser) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        HelperFunctions.showPageLoader(context);
      });
    }

    return Scaffold(
      backgroundColor: context.backgroundColor,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Row(
          children: [
            ChatImage(
              imageUrl: profileImageId,
              size: context.isSmallDevice ? 38.sp : 44.sp,
            ),
            SizedBox(width: 20.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: displayName,
                  size: 16.sp,
                  fontFamily: "Lato",
                  weight: FontWeight.w600,
                  color: context.textBlackColor,
                ),
                _PresenceIndicator(userId: otherId),
              ],
            ),
            const Spacer(),
            CustomLabelDropDown(
              hintText: "",
              isDropFullWidth: false,
              items: const ["View Profile", "Unmatch", "Report"],
              customChild: IconBuilder(
                iconPath: AppImage.moreIcon,
                size: 20.sp,
                color: context.primaryColor,
              ),
              onChange: (value) {
                ref.read(chatRoomProvider.notifier).handleChatMore(
                      context,
                      type: value,
                      matchId: conversationId,
                      reportedId: otherId,
                    );
              },
            ),
          ],
        ),
      ),

      // ----------------------------
      // 🎙️ Bottom Input Bar
      // ----------------------------
      // bottomNavigationBar: SafeArea(
      //   top: false,
      //   child: Padding(
      //     padding: EdgeInsets.only(
      //       left: 12.w,
      //       right: 12.w,
      //       bottom: MediaQuery.of(context).viewInsets.bottom + 8,
      //     ),
      //     child: AnimatedSwitcher(
      //       duration: const Duration(milliseconds: 200),
      //       child: isRecording
      //           ? AnimatedContainer(
      //               key: const ValueKey('recordingBar'),
      //               duration: const Duration(milliseconds: 250),
      //               padding: const EdgeInsets.symmetric(horizontal: 12),
      //               height: 65,
      //               decoration: BoxDecoration(
      //                 color: isCancelled.value
      //                     ? context.primaryColor.withValues(alpha: .15)
      //                     : context.secondaryColor.withValues(alpha: .1),
      //                 borderRadius: BorderRadius.circular(12),
      //               ),
      //               child: Row(
      //                 mainAxisAlignment: MainAxisAlignment.center,
      //                 children: [
      //                   const Icon(Icons.mic, color: Colors.redAccent),
      //                   addHorizontalSpacing(8),
      //                   // ⏱️ Timer
      //                   CustomText(
      //                     text: formatDuration(recordingDuration.value),
      //                     weight: FontWeight.bold,
      //                     color: Colors.redAccent,
      //                     size: 15.sp,
      //                   ),
      //                   addHorizontalSpacing(12),
      //                   // 🎵 Waveform animation
      //                   if (!isCancelled.value)
      //                     Row(
      //                       children: List.generate(5, (i) {
      //                         final wave = (math.sin(
      //                                   (waveValue * math.pi * 2) + (i * .8),
      //                                 ) +
      //                                 1) /
      //                             2;
      //                         final height = 8 + (wave * 12);
      //                         return AnimatedContainer(
      //                           duration: const Duration(milliseconds: 150),
      //                           width: 3,
      //                           height: height,
      //                           margin:
      //                               const EdgeInsets.symmetric(horizontal: 2.5),
      //                           decoration: BoxDecoration(
      //                             color: Colors.redAccent,
      //                             borderRadius: BorderRadius.circular(3),
      //                           ),
      //                         );
      //                       }),
      //                     ),
      //                   addHorizontalSpacing(8),
      //                   IconButton(
      //                     icon: const Icon(Icons.stop, color: Colors.redAccent),
      //                     onPressed: () async {
      //                       chatNotifier.handleRecording("stop");
      //                       await chatNotifier.handleSend();
      //                     },
      //                   ),
      //                 ],
      //               ),
      //             )
      //           : Row(
      //               key: const ValueKey('textInputBar'),
      //               crossAxisAlignment: CrossAxisAlignment.center,
      //               children: [
      //                 const Expanded(
      //                   flex: 5,
      //                   child: ChatRoomTextFieldBox(),
      //                 ),
      //                 addHorizontalSpacing(8),
      //                 GestureDetector(
      //                   onLongPressStart: (_) {
      //                     dragOffset.value = 0;
      //                     isCancelled.value = false;
      //                     chatNotifier.handleRecording("start");
      //                   },
      //                   onLongPressMoveUpdate: (details) {
      //                     dragOffset.value += details.offsetFromOrigin.dx;
      //                     if (dragOffset.value < -80) {
      //                       isCancelled.value = true;
      //                     }
      //                   },
      //                   onLongPressEnd: (_) async {
      //                     if (isCancelled.value) {
      //                       chatNotifier.handleRecording("cancel");
      //                       isCancelled.value = false;
      //                     } else {
      //                       chatNotifier.handleRecording("stop");
      //                       await chatNotifier.handleSend();
      //                     }
      //                   },
      //                   child: IconButton(
      //                     icon: Icon(
      //                       Icons.mic,
      //                       color: isRecording
      //                           ? Colors.redAccent
      //                           : context.primaryColor,
      //                     ),
      //                     onPressed: () async {
      //                       if (isRecording) {
      //                         chatNotifier.handleRecording("stop");
      //                         await chatNotifier.handleSend();
      //                       } else {
      //                         chatNotifier.handleRecording("start");
      //                       }
      //                     },
      //                   ),
      //                 ),
      //               ],
      //             ),
      //     ),
      //   ),
      // ),
      bottomNavigationBar: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: const ChatRoomTextFieldBox(),
      ),
      // ----------------------------
      // 💬 Chat body
      // ----------------------------
      body: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          controller: chatRoomState.scrollController,
          padding: EdgeInsets.symmetric(
            horizontal: Constants.pageHorizontalPadding,
          ),
          children: const [
            MessageConversationBuilder(),
          ],
        ),
      ),
    );
  }
}

// ----------------------------
// 🖼️ Chat Image Widget
// ----------------------------
class ChatImage extends StatelessWidget {
  final String imageUrl;
  final double size;
  const ChatImage({
    super.key,
    required this.imageUrl,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: SwipeImageWidget(
        imageUrl: imageUrl,
        height: size,
        width: size,
        usePlaceholder: true,
      ),
    );
  }
}

class _PresenceIndicator extends ConsumerWidget {
  final String userId;
  const _PresenceIndicator({required this.userId});

  String _formatLastSeen(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (userId.isEmpty) {
      // No user to track → show grey offline dot
      return const StaticDot(color: Colors.grey);
    }

    final presence = ref.watch(presenceProvider(userId));

    final Color dotColor =
        presence.online ? const Color(0xFF13E398) : Colors.grey;
    final String statusText = presence.online
        ? 'Online'
        : (presence.lastSeen != null
            ? 'Last seen ${_formatLastSeen(presence.lastSeen!)}'
            : 'Offline');

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StaticDot(color: dotColor),
        SizedBox(width: 6.w),
        CustomText(
          text: statusText,
          size: 11.sp,
          color: context.textGreyColor,
        ),
      ],
    );
  }
}

class StaticDot extends StatelessWidget {
  final Color color;
  const StaticDot({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: const SizedBox(width: 8, height: 8),
    );
  }
}
