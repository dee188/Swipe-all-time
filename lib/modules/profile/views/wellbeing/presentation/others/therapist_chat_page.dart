import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/chat/domain/states/agora_state.dart';
import 'package:swipe/modules/chat/presentation/audio_call/view/video_call_view.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/therapist_view_model.dart';

class TherapistChatPage extends HookConsumerWidget {
  final String userName;
  final String userImage;
  final String duration;
  const TherapistChatPage({
    super.key,
    required this.userImage,
    required this.userName,
    required this.duration,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(therapistsViewModelProvider);
    final notifier = ref.read(therapistsViewModelProvider.notifier);
    final profileInfo = ref.read(profileViewModelProvider).profileDetails;

    final chatId = useState<String>('therapist_1');
    final messages = useState<List<ChatMessage>>([]);
    final scrollController = useScrollController();
    final textController = useTextEditingController();
    final isInitialized = useState(false);

    /// 1️⃣ Request token on startup
    useEffect(() {
      Future.microtask(() async {
        final ttlSeconds = int.parse(duration) * 60;
        await notifier.requestChatToken(
          type: state.videoToken?.type ?? 'chat',
          uid: HiveStorage.userId.toString(),
          ttlSeconds: ttlSeconds,
        );
      });
      return null;
    }, []);

    /// 2️⃣ Initialize SDK once token is ready
    useEffect(() {
      Future.microtask(() async {
        final token = state.chatToken?.token;
        if (!isInitialized.value && token != null && token.isNotEmpty) {
          await _initSDK(token, ref);
          _addChatListener(messages, scrollController);
          isInitialized.value = true;
        }
      });

      return () {
        ChatClient.getInstance.chatManager
            .removeEventHandler('THERAPIST_CHAT_HANDLER');
        ChatClient.getInstance.chatManager
            .removeMessageEvent('THERAPIST_CHAT_HANDLER');
      };
    }, [state.chatToken?.token]);

    RecieverlUserInfo receiverInfo = RecieverlUserInfo(
      name: HiveStorage.fullName.toString(),
      profileImageUrl: profileInfo?.images?.first ?? "",
    );
    final now = DateTime.now();
    final formattedTime = TimeOfDay.fromDateTime(now).format(context);

    /// 3️⃣ UI
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        _signOut();
      },
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          leadingWidth: 60.w,
          leading: GestureDetector(
            onTap: () {
              Get.back();
              _signOut();
            },
            child: Padding(
              padding: EdgeInsets.only(left: 16.w),
              child: Center(
                child: SvgPicture.asset(
                  AppImage.backIcon,
                  colorFilter: ColorFilter.mode(
                    context.primaryColor,
                    BlendMode.srcIn,
                  ),
                  height: 24.h,
                  width: 24.w,
                ),
              ),
            ),
          ),
          titleSpacing: 0,
          title: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: SwipeImageWidget(
                  imageUrl: userImage,
                  allowFullScreen: true,
                  usePlaceholder: true,
                  fit: BoxFit.cover,
                  width: 40.w,
                  height: 40.h,
                ),
              ),
              SizedBox(width: 10.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomText(
                    text: userName,
                    size: 16.sp,
                    weight: FontWeight.w600,
                    color: context.blackColor,
                  ),
                  CustomText(
                    text: "Active now",
                    size: 12.sp,
                    color: context.ashColor,
                  ),
                ],
              ),
            ],
          ),

          // ✅ Added WhatsApp-style actions
          actions: [
            IconButton(
              icon: const Icon(Icons.videocam_rounded, color: Colors.black),
              onPressed: () {
                log.d("Video call tapped");
                Get.to(CallScreen());
              },
            ),
            IconButton(
              icon: const Icon(Icons.call_rounded, color: Colors.black),
              onPressed: () {
                log.d("Voice call tapped");
                Get.toNamed(
                  Routes.outgoingAudioCallScreen,
                  arguments: receiverInfo,
                );
                // Get.to(IncomingCallView());
              },
            ),
            SizedBox(width: 8.w), // spacing at the right edge
          ],
        ),
        body: Column(
          children: [
            SizedBox(height: 10.h),
            CustomText(
              text: "Your session started at $formattedTime",
              color: context.ashColor,
              size: 12.sp,
            ),
            SizedBox(height: 10.h),

            /// Chat bubble list
            Expanded(
              child: ValueListenableBuilder<List<ChatMessage>>(
                valueListenable: messages,
                builder: (context, msgs, _) {
                  return ListView.builder(
                    controller: scrollController,
                    itemCount: msgs.length,
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                    itemBuilder: (_, index) {
                      final msg = msgs[index];
                      final currentUser = HiveStorage.userId?.toString() ?? "";
                      final isMine =
                          msg.from == currentUser || msg.to == "therapist_1";
                      final content = (msg.body as ChatTextMessageBody).content;

                      // 🎧 Voice note placeholder (detects message containing [voice])
                      final isVoiceNote = content.startsWith('[voice]');
                      final isExpired = content == '[expired]';

                      if (isExpired) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 14.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1E9FF),
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomText(
                                  text: "Your consultation has expired.",
                                  color: const Color(0xFF6C63FF),
                                  weight: FontWeight.w600,
                                  size: 14.sp,
                                ),
                                SizedBox(height: 4.h),
                                CustomText(
                                  text:
                                      "You have to book again to access this therapist.",
                                  color: Colors.grey.shade700,
                                  size: 12.sp,
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      if (isVoiceNote) {
                        // 🎧 Voice note bubble UI
                        return Align(
                          alignment: isMine
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: EdgeInsets.only(
                              top: 6.h,
                              bottom: 6.h,
                              left: isMine ? 60.w : 0,
                              right: isMine ? 0 : 60.w,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 12.h,
                            ),
                            constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(context).size.width * 0.75,
                            ),
                            decoration: BoxDecoration(
                              color: isMine
                                  ? const Color(0xFF6C63FF)
                                      .withValues(alpha: .12)
                                  : context.whiteColor,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(14.r),
                                topRight: Radius.circular(14.r),
                                bottomLeft: Radius.circular(isMine ? 14.r : 0),
                                bottomRight: Radius.circular(isMine ? 0 : 14.r),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      context.blackColor.withValues(alpha: .05),
                                  blurRadius: 3.r,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.play_circle_fill,
                                  size: 30.sp,
                                  color: const Color(0xFF6C63FF),
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        height: 4.h,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF6C63FF)
                                              .withValues(alpha: .3),
                                          borderRadius:
                                              BorderRadius.circular(2),
                                        ),
                                      ),
                                      SizedBox(height: 6.h),
                                      CustomText(
                                        text: "0:37",
                                        size: 10.sp,
                                        color: Colors.grey.shade700,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      return Align(
                        alignment: isMine
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: EdgeInsets.only(
                            top: 6.h,
                            bottom: 6.h,
                            left: isMine ? 60.w : 0,
                            right: isMine ? 0 : 60.w,
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 10.h,
                          ),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75,
                          ),
                          decoration: BoxDecoration(
                            color: isMine
                                ? const Color(0xFF6C63FF).withValues(alpha: .15)
                                : context.whiteColor,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(14.r),
                              topRight: Radius.circular(14.r),
                              bottomLeft: Radius.circular(isMine ? 14.r : 0),
                              bottomRight: Radius.circular(isMine ? 0 : 14.r),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    context.blackColor.withValues(alpha: .05),
                                blurRadius: 3.r,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: isMine
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                text: (msg.body as ChatTextMessageBody).content,
                                size: 15.sp,
                                color: context.blackColor,
                                letterHeight: 1.4,
                              ),
                              SizedBox(height: 4.h),
                              CustomText(
                                text: _formatTime(msg.serverTime),
                                size: 10.sp,
                                color: context.ashColor,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            /// Input bar
            SafeArea(
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 12.w,
                  vertical: 8.h,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: context.blackColor.withValues(alpha: .05),
                      blurRadius: 3.r,
                      offset: const Offset(0, -1),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: textController,
                        onSubmitted: (v) async {
                          if (v.trim().isEmpty) return;
                          await _sendMessage(
                            chatId.value,
                            v.trim(),
                            messages,
                            scrollController,
                            ref,
                            textController,
                          );
                        },
                        cursorColor: const Color(0xFF6C63FF),
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 14.sp,
                        ),
                        textInputAction: TextInputAction.send,
                        decoration: InputDecoration(
                          hintText: "Write your message",
                          hintStyle: TextStyle(
                            color: context.ashColor,
                            fontSize: 14.sp,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 10.h,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25.r),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25.r),
                            borderSide: BorderSide(
                              color: Color(0xFF6C63FF),
                              width: 1.w,
                            ),
                          ),
                        ),
                      ),
                    ),
                    addHorizontalSpacing(8),
                    IconButton(
                      icon: const Icon(
                        Icons.send,
                        color: Color(0xFF6C63FF),
                      ),
                      onPressed: () async {
                        final text = textController.text.trim();
                        if (text.isEmpty) return;
                        await _sendMessage(
                          chatId.value,
                          text,
                          messages,
                          scrollController,
                          ref,
                          textController,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static bool _sdkInitialized = false;
  static bool _isLoggingIn = false;

  // ===== Agora SDK setup =====
  Future<void> _initSDK(String token, WidgetRef ref) async {
    if (_sdkInitialized) {
      log.d("ℹ️ SDK already initialized");
      return _ensureLoggedIn(token, ref);
    }

    try {
      await ChatClient.getInstance.init(
        ChatOptions.withAppKey(
          ApiConstants.agoraAppId,
          autoLogin: false,
        ),
      );
      await ChatClient.getInstance.startCallback();
      _sdkInitialized = true;
      log.d("✅ Agora SDK initialized successfully");
    } on ChatError catch (e) {
      log.d("❌ SDK init failed: ${e.code} - ${e.description}");
      return;
    }

    await _ensureLoggedIn(token, ref);
  }

  Future<void> _ensureLoggedIn(
    String? token,
    WidgetRef ref, {
    bool isRetry = false,
  }) async {
    if (_isLoggingIn) {
      log.d("⚠️ Login already in progress — skipping duplicate call");
      return;
    }

    if (!_sdkInitialized) {
      log.d("⚠️ SDK not initialized yet — initializing now...");
      final t = token ?? ref.read(therapistsViewModelProvider).chatToken?.token;
      if (t != null) {
        await _initSDK(t, ref);
      }
      return;
    }

    final client = ChatClient.getInstance;
    final isLoginBefore = await client.isLoginBefore();

    if (isLoginBefore && client.currentUserId != null) {
      log.d("✅ Already logged in as ${client.currentUserId}");
      return;
    }

    _isLoggingIn = true;
    try {
      var chatToken = token;
      if (chatToken == null || chatToken.isEmpty) {
        log.d("⚠️ No valid token — requesting new one...");
        await ref.read(therapistsViewModelProvider.notifier).requestChatToken(
              type: 'chat',
              uid: HiveStorage.userId.toString(),
              ttlSeconds: 3600,
            );
        chatToken = ref.read(therapistsViewModelProvider).chatToken?.token;
      }

      if (chatToken!.isEmpty) {
        log.d("❌ Cannot login — token still missing.");
        return;
      }

      await client.loginWithToken(HiveStorage.userId.toString(), chatToken);
      log.d("✅ Login successful for ${HiveStorage.userId}");
    } on ChatError catch (e) {
      log.d("❌ Login failed: ${e.code} - ${e.description}");

      // Retry only once if SDK not initialized yet
      if (e.code == 1 && !isRetry) {
        log.d("🔁 Retrying login once after 1 second...");
        await Future.delayed(const Duration(seconds: 1));
        await _ensureLoggedIn(token, ref, isRetry: true);
      } else if (e.code == 1 && isRetry) {
        log.d(
            "🚫 Login retry failed again — giving up to prevent infinite loop.");
      }
    } finally {
      _isLoggingIn = false;
    }
  }

  Future<void> _signOut() async {
    try {
      await ChatClient.getInstance.logout(true);
      log.d("👋 User signed out from Agora Chat.");
    } on ChatError catch (e) {
      log.d("❌ Sign out failed: ${e.code}, ${e.description}");
    }
  }

  // ===== Listeners =====
  void _addChatListener(
    ValueNotifier<List<ChatMessage>> messages,
    ScrollController scrollController,
  ) {
    ChatClient.getInstance.chatManager.addEventHandler(
      'THERAPIST_CHAT_HANDLER',
      ChatEventHandler(
        onMessagesReceived: (newMessages) {
          messages.value = [...messages.value, ...newMessages];
          _scrollToBottom(scrollController);
        },
      ),
    );
  }

  // ===== Sending =====
  Future<void> _sendMessage(
    String chatId,
    String messageContent,
    ValueNotifier<List<ChatMessage>> messages,
    ScrollController scrollController,
    WidgetRef ref,
    TextEditingController controller,
  ) async {
    final client = ChatClient.getInstance;

    if (!_sdkInitialized) {
      log.d("⚠️ SDK not initialized — initializing before send");
      final state = ref.read(therapistsViewModelProvider);
      final token = state.chatToken?.token;
      if (token != null && token.isNotEmpty) {
        await _initSDK(token, ref);
      } else {
        log.d("❌ Cannot send — missing chat token");
        return;
      }
    }

    final isLoggedIn =
        await client.isLoginBefore() && client.currentUserId != null;
    if (!isLoggedIn) {
      log.d("⚠️ Not logged in — attempting re-login...");
      final token = ref.read(therapistsViewModelProvider).chatToken?.token;
      if (token != null && token.isNotEmpty) {
        await _ensureLoggedIn(token, ref);
      } else {
        await ref.read(therapistsViewModelProvider.notifier).requestChatToken(
              type: 'chat',
              uid: HiveStorage.userId.toString(),
              ttlSeconds: 3600,
            );
        final newToken = ref.read(therapistsViewModelProvider).chatToken?.token;
        if (newToken != null && newToken.isNotEmpty) {
          await _ensureLoggedIn(newToken, ref);
        } else {
          log.d("❌ Unable to re-login — aborting send");
          return;
        }
      }
    }

    final msg = ChatMessage.createTxtSendMessage(
      targetId: chatId,
      content: messageContent,
    );
    msg.chatType = ChatType.Chat;

    messages.value = [...messages.value, msg];
    _scrollToBottom(scrollController);

    // Clear input immediately after sending
    controller.clear();

    try {
      await client.chatManager.sendMessage(msg);
      log.d("✅ Sent message: $messageContent");
    } on ChatError catch (e) {
      log.d("❌ Send failed: ${e.code} - ${e.description}");
    }
  }

  // ===== Helpers =====
  void _scrollToBottom(ScrollController scrollController) {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatTime(int timestamp) {
    final date =
        DateTime.fromMillisecondsSinceEpoch(timestamp, isUtc: true).toLocal();
    return "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
  }
}
// import 'package:agora_chat_sdk/agora_chat_sdk.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_hooks/flutter_hooks.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/config/theme/app_theme.dart';
// import 'package:swipe/core/api_handler/constants.dart';
// import 'package:swipe/core/utils/core_utils_exporter.dart';
// import 'package:swipe/core/widget/core_widget_exporter.dart';
// import 'package:swipe/core/widget/spacer.dart';
// import 'package:swipe/cores/others/local_storage.dart';
// import 'package:swipe/modules/profile/views/wellbeing/domain/therapist_view_model.dart';

// class TherapistChatPage extends HookConsumerWidget {
//   const TherapistChatPage({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final state = ref.watch(therapistsViewModelProvider);
//     final notifier = ref.read(therapistsViewModelProvider.notifier);

//     // States
//     final chatId = useState<String?>(null);
//     final messageContent = useState<String?>(null);
//     final logText = useState<List<String>>([]);
//     final scrollController = useScrollController();
//     final isInitialized = useState<bool>(false);

//     // 🔹 Request chat token
//     useEffect(() {
//       Future.microtask(() {
//         notifier.requestChatToken(
//           type: 'chat',
//           uid: HiveStorage.userId.toString(),
//           ttlSeconds: 3600,
//         );
//       });
//       return null;
//     }, []);

//     // 🔹 Initialize Agora Chat SDK safely
//     useEffect(() {
//       Future(() async {
//         if (!isInitialized.value) {
//           await _initSDK(logText, scrollController);
//           _addChatListener(logText, scrollController);
//           isInitialized.value = true;
//         }
//       });

//       return () {
//         ChatClient.getInstance.chatManager
//             .removeEventHandler('UNIQUE_HANDLER_ID');
//         ChatClient.getInstance.chatManager
//             .removeMessageEvent('UNIQUE_HANDLER_ID');
//       };
//     }, []);

//     // --- UI ---
//     return Scaffold(
//       backgroundColor: context.backgroundColor,
//       appBar: PreferredSize(
//         preferredSize: const Size.fromHeight(0),
//         child: AppBar(
//           automaticallyImplyLeading: false,
//           backgroundColor: HexColor("#32174C"),
//           elevation: 0,
//         ),
//       ),
//       body: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 10),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             addVerticalSpacing(AppSpacing.medium),
//             const SwipeBorderBackButton(),
//             addVerticalSpacing(AppSpacing.xxLarge),

//             CustomText(text: "Login userId: ${HiveStorage.userId}"),
//             CustomText(text: "AgoraToken: ${state.chatToken?.token ?? 'null'}"),
//             addVerticalSpacing(AppSpacing.medium),

//             // Sign in / Sign out
//             Row(
//               children: [
//                 Expanded(
//                   child: TextButton(
//                     onPressed: () => _signIn(
//                       logText,
//                       scrollController,
//                       state.chatToken?.token,
//                       isInitialized.value,
//                     ),
//                     style: ButtonStyle(
//                       foregroundColor: WidgetStateProperty.all(Colors.white),
//                       backgroundColor:
//                           WidgetStateProperty.all(Colors.lightBlue),
//                     ),
//                     child: const CustomText(text: "SIGN IN"),
//                   ),
//                 ),
//                 addHorizontalSpacing(AppSpacing.medium),
//                 Expanded(
//                   child: TextButton(
//                     onPressed: () => _signOut(logText, scrollController),
//                     style: ButtonStyle(
//                       foregroundColor: WidgetStateProperty.all(Colors.white),
//                       backgroundColor:
//                           WidgetStateProperty.all(Colors.lightBlue),
//                     ),
//                     child: const CustomText(text: "SIGN OUT"),
//                   ),
//                 ),
//               ],
//             ),

//             addVerticalSpacing(AppSpacing.medium),

//             // Chat fields
//             CustomLabelTextField(
//               hintText: "Enter recipient's userId",
//               onChange: (value) => chatId.value = value,
//             ),
//             addVerticalSpacing(AppSpacing.medium),

//             CustomLabelTextField(
//               hintText: "Enter message",
//               onChange: (value) => messageContent.value = value,
//             ),

//             addVerticalSpacing(AppSpacing.medium),

//             SwipeButton(
//               width: 200,
//               text: "SEND TEXT",
//               onClick: () {
//                 _sendMessage(
//                   chatId.value,
//                   messageContent.value,
//                   logText,
//                   scrollController,
//                 );
//               },
//             ),
//             // Logs
//             addVerticalSpacing(AppSpacing.medium),
//             Expanded(
//               child: ListView.builder(
//                 controller: scrollController,
//                 itemCount: logText.value.length,
//                 itemBuilder: (_, index) => CustomText(
//                   text: logText.value[index],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // --- SDK Initialization ---
//   Future<void> _initSDK(
//     ValueNotifier<List<String>> logText,
//     ScrollController scrollController,
//   ) async {
//     try {
//       final options = ChatOptions(
//         appKey: ApiConstants.agoraAppId,
//         autoLogin: false, // ❗ set false; we'll handle login manually
//       );

//       await ChatClient.getInstance.init(options);
//       await ChatClient.getInstance.startCallback();

//       _addLogToConsole(
//           "Agora Chat SDK initialized successfully", logText, scrollController);
//     } catch (e) {
//       _addLogToConsole("SDK init failed: $e", logText, scrollController);
//     }
//   }

//   // --- Add Listeners ---
//   void _addChatListener(
//     ValueNotifier<List<String>> logText,
//     ScrollController scrollController,
//   ) {
//     ChatClient.getInstance.chatManager.addEventHandler(
//       'UNIQUE_HANDLER_ID',
//       ChatEventHandler(
//         onMessagesReceived: (messages) =>
//             _onMessagesReceived(messages, logText, scrollController),
//       ),
//     );

//     ChatClient.getInstance.chatManager.addMessageEvent(
//       'UNIQUE_HANDLER_ID',
//       ChatMessageEvent(
//         onSuccess: (msgId, msg) => _addLogToConsole(
//           "Sent message: ${(msg.body as ChatTextMessageBody).content} to: ${msg.to}",
//           logText,
//           scrollController,
//         ),
//         onError: (msgId, msg, error) => _addLogToConsole(
//           "Send failed, code: ${error.code}, desc: ${error.description}",
//           logText,
//           scrollController,
//         ),
//       ),
//     );
//   }

//   // --- Authentication ---
//   Future<void> _signIn(
//     ValueNotifier<List<String>> logText,
//     ScrollController scrollController,
//     String? token,
//     bool initialized,
//   ) async {
//     if (!initialized) {
//       _addLogToConsole("SDK not initialized yet.", logText, scrollController);
//       return;
//     }

//     if (token == null || token.isEmpty) {
//       _addLogToConsole("Token is null or empty.", logText, scrollController);
//       return;
//     }

//     try {
//       await ChatClient.getInstance.loginWithToken(
//         HiveStorage.userId.toString(),
//         token,
//       );
//       _addLogToConsole(
//         "Login succeed: ${HiveStorage.userId}",
//         logText,
//         scrollController,
//       );
//     } on ChatError catch (e) {
//       _addLogToConsole(
//         "Login failed: ${e.code}, ${e.description}",
//         logText,
//         scrollController,
//       );
//     }
//   }

//   Future<void> _signOut(
//     ValueNotifier<List<String>> logText,
//     ScrollController scrollController,
//   ) async {
//     try {
//       await ChatClient.getInstance.logout(true);
//       _addLogToConsole("Sign out succeed", logText, scrollController);
//     } on ChatError catch (e) {
//       _addLogToConsole(
//         "Sign out failed: ${e.code}, ${e.description}",
//         logText,
//         scrollController,
//       );
//     }
//   }

//   // --- Send Message ---
//   Future<void> _sendMessage(
//     String? chatId,
//     String? messageContent,
//     ValueNotifier<List<String>> logText,
//     ScrollController scrollController,
//   ) async {
//     if (chatId == null || messageContent == null || chatId.isEmpty) {
//       _addLogToConsole(
//           "Chat ID or message is empty", logText, scrollController);
//       return;
//     }

//     try {
//       // Create text message
//       final msg = ChatMessage.createTxtSendMessage(
//         targetId: chatId,
//         content: messageContent,
//       );

//       // (optional) specify type
//       msg.chatType =
//           ChatType.Chat; // for single chat; use ChatType.GroupChat for groups

//       // Send and wait for completion
//       await ChatClient.getInstance.chatManager.sendMessage(msg);

//       _addLogToConsole(
//         "Message sent successfully to $chatId: $messageContent",
//         logText,
//         scrollController,
//       );
//     } on ChatError catch (e) {
//       _addLogToConsole(
//         "Message send failed: ${e.code}, ${e.description}",
//         logText,
//         scrollController,
//       );
//     }
//   }

//   // --- Message Received Handler ---
//   void _onMessagesReceived(
//     List<ChatMessage> messages,
//     ValueNotifier<List<String>> logText,
//     ScrollController scrollController,
//   ) {
//     for (var msg in messages) {
//       if (msg.body is ChatTextMessageBody) {
//         final body = msg.body as ChatTextMessageBody;
//         _addLogToConsole(
//           "Received text: ${body.content} from: ${msg.from}",
//           logText,
//           scrollController,
//         );
//       } else {
//         _addLogToConsole(
//           "Received ${msg.body.type.name} from: ${msg.from}",
//           logText,
//           scrollController,
//         );
//       }
//     }
//   }

//   // --- Logging Helper ---
//   void _addLogToConsole(
//     String log,
//     ValueNotifier<List<String>> logText,
//     ScrollController scrollController,
//   ) {
//     final updated = List<String>.from(logText.value)
//       ..add("${DateTime.now().toString().split('.').first}: $log");
//     logText.value = updated;

//     Future.delayed(const Duration(milliseconds: 200), () {
//       if (scrollController.hasClients) {
//         scrollController.jumpTo(scrollController.position.maxScrollExtent);
//       }
//     });
//   }
// }
