import 'dart:async';
import 'dart:convert';

import 'package:app_links/app_links.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart';
import 'package:appwrite/models.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' as getx;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/core/api_handler/appwrite_error_handler.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/data/state/user_session.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/authentication/domain/view_state/app_write_state.dart';
import 'package:swipe/modules/conversations/data/models/all_models.dart';

// ----------------------------
// 🔵 Riverpod Provider
// ----------------------------
final appWriteNotifierProvider =
    StateNotifierProvider<AppWriteNotifier, AppWriteState>(
  (ref) => AppWriteNotifier(ref),
);

// ----------------------------
// 🟡 Riverpod Notifier (OAuth)
// ----------------------------
class AppWriteNotifier extends StateNotifier<AppWriteState> {
  final Ref ref;

  AppWriteNotifier(this.ref) : super(const AppWriteState()) {
    _listenForOAuthRedirects();
  }

  final Account _account = Account(AppWriteServices.client);
  final AppLinks appLinks = AppLinks();

  void navigateToDashboard() {
    getx.Get.offNamedUntil(
      Routes.dashboardScreen,
      ModalRoute.withName(Routes.introScreen),
    );
  }

  void _listenForOAuthRedirects() {
    appLinks.uriLinkStream.listen((Uri? uri) async {
      if (uri == null) return;

      if (uri.toString().contains('success')) {
        log.d('OAuth redirect success → completing session fetch');
        await handlePostOAuth();
      } else if (uri.toString().contains('failure')) {
        log.d('OAuth login failed');
        if (mounted) {
          state = state.copyWith(isLoading: false, currentProvider: null);
        }
      }
    });
  }

  Future<String?> _askForPassword() async {
    final controller = TextEditingController();

    return await getx.Get.dialog<String>(
      AlertDialog(
        title: const Text("Enter Password"),
        content: TextField(
          controller: controller,
          obscureText: true,
          decoration: const InputDecoration(labelText: "Your Password"),
        ),
        actions: [
          TextButton(
            onPressed: () => getx.Get.back(),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => getx.Get.back(result: controller.text),
            child: const Text("Continue"),
          ),
        ],
      ),
    );
  }

  Future<void> _beginAccountMerge(
    OAuthProvider provider,
    String email,
  ) async {
    try {
      log.d("🔗 Starting account merge for $email…");

      // 1. User logs in using original email/password
      final pw = await _askForPassword();

      if (pw == null || pw.isEmpty) {
        getx.Get.snackbar("Cancelled", "Account merge aborted.");
        return;
      }

      final session = await _account.createEmailPasswordSession(
        email: email,
        password: pw,
      );

      log.d("Logged into existing account → ${session.userId}");

      // 2. Create OAuth link session
      await _account.createOAuth2Session(provider: provider);

      log.d("OAuth provider linked successfully.");

      // 3. Fetch latest session + user
      // final user = await _account.get();
      final newSession = await _account.getSession(sessionId: 'current');

      // 4. Update locally
      HiveStorage.accessToken = newSession.providerAccessToken;
      HiveStorage.userId = newSession.userId;

      // 5. Navigate
      navigateToDashboard();

      getx.Get.snackbar(
        "Accounts Linked",
        "Your Google/Apple account is now linked.",
        snackPosition: getx.SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e, st) {
      log.e("Account merge failed: $e\n$st");
      getx.Get.snackbar(
        "Merge Failed",
        "We couldn't link the accounts. Try again.",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  String? _extractEmailFromAppwriteError(AppwriteException e) {
    try {
      final res = e.response;

      // Appwrite error structure: response = Map<String, dynamic>
      if (res is Map<String, dynamic>) {
        final map = res as Map<String, dynamic>;
        return map['email'] as String? ?? map['identifier'] as String?;
      }
      if (res is List && (res as List).isNotEmpty) {
        return (res as List)[0] as String?;
      }

      // Try detect email inside the message text
      final msg = (e.message ?? "").toLowerCase();
      final match = RegExp(r'[\w\.-]+@[\w\.-]+\.\w+').firstMatch(msg);
      return match?.group(0);
    } catch (_) {
      return null;
    }
  }

  Future<void> signInWithProvider(OAuthProvider provider) async {
    if (!mounted) return;
    state = state.copyWith(isLoading: true, currentProvider: provider);

    try {
      log.d('Starting OAuth for ${provider.name}…');
      AppWriteServices.logConfig();

      await _account.createOAuth2Session(provider: provider);

      // For Web
      await handlePostOAuth();

      log.d('Waiting for OAuth redirect on mobile…');
    } on AppwriteException catch (e, st) {
      final parsed = AppwriteErrorHandler.parse(e);
      if (e.code == 409) {
        final email = _extractEmailFromAppwriteError(e);

        if (email == null) {
          log.e("⚠️ Could not extract email for merge from 409 error.");
          getx.Get.snackbar(
            "Error",
            "Account already exists, but email could not be detected.",
            snackPosition: getx.SnackPosition.TOP,
            backgroundColor: Colors.red.shade700,
            colorText: Colors.white,
          );

          if (mounted) {
            state = state.copyWith(isLoading: false, currentProvider: null);
          }
          return;
        }

        await _beginAccountMerge(provider, email);

        if (mounted) {
          state = state.copyWith(isLoading: false, currentProvider: null);
        }
        return;
      }
      getx.Get.snackbar(
        'Login Failed',
        parsed,
        snackPosition: getx.SnackPosition.TOP,
        backgroundColor: HexColor('#32174C'),
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );

      LoggerService.logError(
        error: e,
        stackTrace: st,
        reason: 'OAuthLogin',
        errorCode: 'APPWRITE_OAUTH_${e.code}',
      );

      if (mounted) {
        state = state.copyWith(isLoading: false, currentProvider: null);
      }
    } catch (e, st) {
      LoggerService.logError(
        error: e,
        stackTrace: st,
        reason: 'OAuthLoginUnknown',
        errorCode: 'UNKNOWN_OAUTH_ERR',
      );

      getx.Get.snackbar(
        'Login Failed',
        'Something went wrong. Please try again.',
        snackPosition: getx.SnackPosition.TOP,
        backgroundColor: HexColor('#32174C'),
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );

      if (mounted) {
        state = state.copyWith(isLoading: false, currentProvider: null);
      }
    }
  }

  Future<void> handlePostOAuth() async {
    try {
      if (!mounted) return;
      state = state.copyWith(isLoading: true);

      final notifier = ref.read(authViewModelProvider.notifier);
      notifier.setSocialAuthLoading(true);

      User user;
      Session session;

      try {
        user = await _account.get();
        session = await _account.getSession(sessionId: 'current');
        if (user.email.isEmpty) {
          getx.Get.snackbar(
            "Account Issue",
            "This email is already associated with an account. Please login normally.",
            backgroundColor: Colors.orange.shade700,
            colorText: Colors.white,
          );
          if (mounted) {
            state = state.copyWith(isLoading: false);
          }
          return;
        }
      } on AppwriteException catch (e, st) {
        final parsed = AppwriteErrorHandler.parse(e);

        if (e.code == 409) {
          log.e("Account already exists (OAuth): $parsed");

          if (mounted) {
            state = state.copyWith(isLoading: false);
          }
          ref.read(authViewModelProvider.notifier).setSocialAuthLoading(false);

          getx.Get.snackbar(
            "Account Already Exists",
            "This email is already registered.\nTry logging in instead.",
            snackPosition: getx.SnackPosition.TOP,
            backgroundColor: Colors.orange.shade700,
            colorText: Colors.white,
          );

          return;
        }

        // fallback for other errors
        log.e("OAuth session fetch failed: $parsed\n$st");
        if (mounted) {
          state = state.copyWith(isLoading: false);
        }
        ref.read(authViewModelProvider.notifier).setSocialAuthLoading(false);
        return;
      }

      log.d('OAuth complete → user: ${user.email}, session: ${session.$id}');

      final newSession = UserSession(
        email: user.email,
        userId: user.$id,
        fullName: user.name,
        sessionId: session.$id,
      );

      HiveStorage.sessionId = session.$id;
      HiveStorage.userId = session.userId;
      HiveStorage.accessToken = session.providerAccessToken;

      HiveStorage.userPlan = user.labels.toString().contains('premium')
          ? 'PremiumUser'
          : user.labels.toString().contains('basic')
              ? 'BasicUser'
              : 'TrialUser';

      if (mounted) {
        state = state.copyWith(
          session: newSession,
          isLoading: false,
          currentProvider: null,
        );
      }

      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await Future.delayed(const Duration(milliseconds: 300));

        await notifier.oAuth(
          sessionId: session.$id,
          userId: session.userId,
          email: user.email,
          name: user.name,
        );
      });
    } catch (e, st) {
      LoggerService.logError(
        error: e,
        stackTrace: st,
        reason: 'handlePostOAuth',
        errorCode: 'OAUTH_POST_PROCESS',
      );

      if (mounted) {
        state = state.copyWith(isLoading: false);
      }
      ref.read(authViewModelProvider.notifier).setSocialAuthLoading(false);
    }
  }

  Future<void> signOut(String sessionId) async {
    try {
      await _account.deleteSession(sessionId: sessionId);
    } catch (e) {
      log.d('Sign-out failed: $e');
    } finally {
      // Check if the notifier is still mounted before updating state
      if (mounted) {
        state = const AppWriteState();
      }
    }
  }
}

// ----------------------------
// 🔵 Static Appwrite Client Setup
// ----------------------------
class AppWriteServices {
  static const String endpoint = Endpoints.appWriteUrl;
  static final String projectId = ApiConstants.projectId;
  static const bool selfSigned = true;

  static final Client client = Client()
      .setEndpoint(endpoint)
      .setProject(projectId)
      // .setSession(HiveStorage.accessToken) // Removed: HiveStorage.accessToken is a custom server JWT, not an Appwrite session.
      .setSelfSigned(status: selfSigned);
  // .setDevKey(
  //     '20a565a508755d1c0ac8771e31d051ec5bfae66c1669d66a3ce81b4631cea2880da2c6e0c84bf5aa5d2dd8586f34a03fcee7f3d3aa89edd377d7635dfff9c52729c30f2234032713d2e7ecbc2e1d3af69d086d30cccc9938b7b44bdcf55e067fb45ab9d3c546fa3ffe89f06ee7b7347b5a3f59665832a9fb6a23514e15deb41a')

  static void logConfig() {
    final projectFromClient = client.config['project'];
    log.d(
      'APPWRITE CONFIG → { endpoint: $endpoint, project: $projectFromClient, selfSigned: $selfSigned }',
    );
    log.d('=== OAuth Debug Info ===');
    log.d('Project ID from code: ${ApiConstants.projectId}');
    log.d('======================');
  }

  static final Account account = Account(client);
  static final Databases _database = Databases(client);
  static final Storage _storage = Storage(client);
  static final Realtime realtime = Realtime(client);

  /// Create (or get) a 1:1 conversation for [userIds] (order-insensitive).
  static Future<Conversation?> createOrGetConversation({
    required List<String> userIds,
    required String senderId,
    String? firstMessageText,
  }) async {
    assert(userIds.length >= 2, 'userIds must contain at least 2 users');

    try {
      final sorted = List<String>.from(userIds)..sort();

      // Try find existing (for 1:1)
      final existing = await _database.listDocuments(
        databaseId: ApiConstants.swipeDB,
        collectionId: ApiConstants.conversationCollectionId,
        queries: [
          ...sorted.map((id) => Query.contains('userIds', id)),
          Query.limit(1),
        ],
      );

      if (existing.total > 0) {
        final doc = existing.documents.first;
        final convo = Conversation.fromJson({
          ...doc.data,
          r'$id': doc.$id,
          r'$createdAt': doc.$createdAt,
          r'$updatedAt': doc.$updatedAt,
        });

        if (firstMessageText != null && firstMessageText.trim().isNotEmpty) {
          await sendMessage(
            conversationId: convo.id,
            senderId: senderId,
            text: firstMessageText,
          );
        }
        return convo;
      }

      final now = DateTime.now();
      final created = await _database.createDocument(
        databaseId: ApiConstants.swipeDB,
        collectionId: ApiConstants.conversationCollectionId,
        documentId: ID.unique(),
        data: {
          'userIds': sorted,
          'senderId': senderId,
          'lastMessagePreview': firstMessageText ?? '',
          'createdAt': now.millisecondsSinceEpoch,
          'lastMessageAt': now.millisecondsSinceEpoch,
        },
      );

      final convo = Conversation.fromJson({
        ...created.data,
        r'$id': created.$id,
        r'$createdAt': created.$createdAt,
        r'$updatedAt': created.$updatedAt,
      });

      if (firstMessageText != null && firstMessageText.trim().isNotEmpty) {
        await sendMessage(
          conversationId: convo.id,
          senderId: senderId,
          text: firstMessageText,
        );
      }

      return convo;
    } catch (e) {
      log.d('createOrGetConversation error: $e');
      return null;
    }
  }

  static Future<Message?> sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
    String kind = 'text',
    String? attachmentUrl,
    String? attachmentType,
  }) async {
    try {
      final now = DateTime.now();
      final nowMs = now.millisecondsSinceEpoch;

      // Create message (⚠️ includes required createdAt)
      final created = await _database.createDocument(
        databaseId: ApiConstants.swipeDB,
        collectionId: ApiConstants.messageCollectionId,
        documentId: ID.unique(),
        data: {
          'conversationId': conversationId,
          'senderId': senderId,
          'text': text,
          'kind': kind,
          if (attachmentUrl != null) 'attachmentUrl': attachmentUrl,
          if (attachmentType != null) 'attachmentType': attachmentType,
          'readBy': <String>[],
          'createdAt': nowMs,
        },
      );

      // Update conversation preview + timestamp
      await _database.updateDocument(
        databaseId: ApiConstants.swipeDB,
        collectionId: ApiConstants.conversationCollectionId,
        documentId: conversationId,
        data: {
          'lastMessagePreview':
              (attachmentType == null || attachmentType.isEmpty)
                  ? text
                  : '[${attachmentType.toUpperCase()}]',
          'lastMessageAt': nowMs,
          'senderId': senderId,
        },
      );

      return Message.fromJson({
        ...created.data,
        r'$id': created.$id,
        r'$createdAt': created.$createdAt,
        r'$updatedAt': created.$updatedAt,
      });
    } catch (e, st) {
      log.e('sendMessage error: $e\n$st');
      return null;
    } finally {
      // 🔔 Fire-and-forget notification
      _handlePushNotification(
        conversationId: conversationId,
        senderId: senderId,
        text: text,
        kind: kind,
      );
    }
  }

  static Future<void> _handlePushNotification({
    required String conversationId,
    required String senderId,
    required String text,
    required String kind,
  }) async {
    try {
      // 1. Fetch conversation to find recipient
      final convoDoc = await _database.getDocument(
        databaseId: ApiConstants.swipeDB,
        collectionId: ApiConstants.conversationCollectionId,
        documentId: conversationId,
      );

      final userIds = List<String>.from(convoDoc.data['userIds'] ?? []);
      final recipientId = userIds.firstWhere(
        (id) => id != senderId,
        orElse: () => '',
      );

      if (recipientId.isEmpty) return;

      // 2. Get recipient's token
      final token = await getUserToken(recipientId);
      if (token == null || token.isEmpty) return;

      // 3. Get sender name/image
      final senderDoc = await getUser(senderId);
      final senderName = senderDoc?.data['name'] ?? 'Someone';
      final senderImage = senderDoc?.data['profileImg'] ?? '';

      // 4. Prepare body
      final body = kind == 'text'
          ? text
          : 'Sent a ${kind.replaceAll('audio', 'voice message')}';

      // 5. Send
      await sendNotificationToOtherUser(
        notificationTitle: '$senderName sent you a message',
        notificationBody: body,
        deviceToken: token,
        data: {
          'type': 'chat',
          'conversationId': conversationId,
          'senderId': senderId,
          'senderName': senderName,
          'senderImage': senderImage,
        },
      );
    } catch (e) {
      log.d('Failed to send push notification: $e');
    }
  }

  /// Convenience: send a message that’s primarily an attachment.
  static Future<Message?> sendAttachmentMessage({
    required String conversationId,
    required String senderId,
    required String attachmentUrl,
    required String attachmentType, // e.g. 'audio/mpeg', 'image/jpeg'
    String? previewText,
    String kind = 'attachment',
  }) {
    return sendMessage(
      conversationId: conversationId,
      senderId: senderId,
      text: previewText ?? '[${attachmentType.toUpperCase()}]',
      kind: kind,
      attachmentUrl: attachmentUrl,
      attachmentType: attachmentType,
    );
  }

  /// Get a user's conversations ordered by most recent activity.
  static Future<List<Conversation>> getUserConversations(
    String userId, {
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final res = await _database.listDocuments(
        databaseId: ApiConstants.swipeDB,
        collectionId: ApiConstants.conversationCollectionId,
        queries: [
          Query.contains('userIds', userId),
          Query.orderDesc('lastMessageAt'),
          Query.limit(limit),
          if (offset > 0) Query.offset(offset),
        ],
      );

      return res.documents
          .map((doc) => Conversation.fromJson({
                ...doc.data,
                r'$id': doc.$id,
                r'$createdAt': doc.$createdAt,
                r'$updatedAt': doc.$updatedAt,
              }))
          .toList();
    } catch (e) {
      log.d('getUserConversations error: $e');
      return [];
    }
  }

  /// Get messages for a conversation.
  static Future<List<Message>> getConversationMessages(
    String conversationId, {
    int limit = 100,
    int offset = 0,
    bool newestFirst = true,
  }) async {
    try {
      final res = await _database.listDocuments(
        databaseId: ApiConstants.swipeDB,
        collectionId: ApiConstants.messageCollectionId,
        queries: [
          Query.equal('conversationId', conversationId),
          newestFirst
              ? Query.orderDesc(r'$createdAt')
              : Query.orderAsc(r'$createdAt'),
          Query.limit(limit),
          Query.offset(offset),
        ],
      );

      return res.documents
          .map((doc) => Message.fromJson({
                ...doc.data,
                r'$id': doc.$id,
                r'$createdAt': doc.$createdAt,
                r'$updatedAt': doc.$updatedAt,
              }))
          .toList();
    } catch (e) {
      log.d('getConversationMessages error: $e');
      return [];
    }
  }

// static Future<List<Message>> getConversationMessages(
  //   String conversationId, {
  //   bool newestFirst = false,
  //   int limit = 100,
  //   int offset = 0,
  // }) async {
  //   final result = await _database.listDocuments(
  //     databaseId: ApiConstants.swipeDB,
  //     collectionId: ApiConstants.messageCollectionId,
  //     queries: [
  //       Query.equal('conversationId', conversationId),
  //       Query.limit(limit),
  //       Query.offset(offset),
  //       if (newestFirst)
  //         Query.orderDesc('createdAt')
  //       else
  //         Query.orderAsc('createdAt'),
  //     ],
  //   );
  //   return result.documents.map((doc) => Message.fromJson(doc.data)).toList();
  // }
  static Future<void> markMessageRead({
    required String messageId,
    required String userId,
  }) async {
    try {
      final doc = await _database.getDocument(
        databaseId: ApiConstants.swipeDB,
        collectionId: ApiConstants.messageCollectionId,
        documentId: messageId,
      );
      final List<String> readBy =
          List<String>.from((doc.data['readBy'] as List?) ?? []);
      if (!readBy.contains(userId)) {
        readBy.add(userId);
        await _database.updateDocument(
          databaseId: ApiConstants.swipeDB,
          collectionId: ApiConstants.messageCollectionId,
          documentId: messageId,
          data: {'readBy': readBy},
        );
      }
    } catch (e) {
      log.d('markMessageRead error: $e');
    }
  }

  static Future<void> deleteMessage(String messageId) async {
    try {
      await _database.deleteDocument(
        databaseId: ApiConstants.swipeDB,
        collectionId: ApiConstants.messageCollectionId,
        documentId: messageId,
      );
    } catch (e) {
      log.d('deleteMessage error: $e');
    }
  }

  static Future<void> editMessage({
    required String messageId,
    required String newText,
  }) async {
    try {
      await _database.updateDocument(
        databaseId: ApiConstants.swipeDB,
        collectionId: ApiConstants.messageCollectionId,
        documentId: messageId,
        data: {'text': newText},
      );
    } catch (e) {
      log.d('editMessage error: $e');
    }
  }

  // ----------------------------
  // 🔔 Notifications (FCM via Appwrite Functions/HTTP)
  // ----------------------------
  static Future<void> createPushTarget({required String userId}) async {
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      await account.createPushTarget(
        targetId: userId,
        identifier: fcmToken.toString(),
        providerId: ApiConstants.fcmProvider,
      );
      HiveStorage.fcmToken = fcmToken.toString();
    } catch (e) {
      log.d('Error creating push target: $e');
    }
  }

  static Future<void> sendNotificationToOtherUser({
    required String notificationTitle,
    required String notificationBody,
    required String deviceToken,
    Map<String, dynamic>? data,
  }) async {
    try {
      final body = {
        'deviceToken': deviceToken,
        'message': {
          'title': notificationTitle,
          'body': notificationBody,
        },
        if (data != null) 'data': data,
      };

      final response = await http.post(
        Uri.parse('https://${ApiConstants.projectId}.appwrite.global/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        log.d('Notification sent');
      } else {
        log.d('Notification failed with status ${response.statusCode}');
      }
    } catch (e) {
      log.d('Notification error: $e');
    }
  }

  // ----------------------------
  //  Users + tokens
  // ----------------------------
  static Future<Document?> getUser(String userId) async {
    try {
      return await _database.getDocument(
        databaseId: ApiConstants.swipeDB,
        collectionId: ApiConstants.userProfileCollection,
        documentId: userId,
      );
    } catch (e) {
      log.d('Get user error: $e');
      return null;
    }
  }

  static Future<String?> getUserToken(String userId) async {
    try {
      final doc = await _database.getDocument(
        databaseId: ApiConstants.swipeDB,
        collectionId: ApiConstants.notificationCollection,
        documentId: userId,
      );

      final tokens = (doc.data['fcmTokens'] as List?)?.cast<String>() ?? [];
      if (tokens.isNotEmpty) {
        final latestToken = tokens.last;
        HiveStorage.fcmToken = latestToken;
        return latestToken;
      } else {
        HiveStorage.fcmToken = '';
        return null;
      }
    } catch (e, st) {
      log.d('Token fetch error for $userId: $e\n$st');
      return null;
    }
  }

  // ----------------------------
  // 📦 File uploads
  // ----------------------------
  static Future<Map<String, dynamic>?> uploadFileWithPicker({
    required String bucketId,
    required String userId,
  }) async {
    try {
      final selection = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );
      if (selection == null || selection.files.isEmpty) return null;

      final picked = selection.files.single;

      final uploaded = await _storage.createFile(
        bucketId: bucketId,
        fileId: ID.unique(),
        file: kIsWeb
            ? InputFile.fromBytes(
                bytes: picked.bytes!,
                filename: picked.name,
              )
            : InputFile.fromPath(
                path: picked.path!,
                filename: picked.name,
              ),
        permissions: [
          Permission.read(Role.user(userId)),
          Permission.write(Role.user(userId)),
        ],
      );

      return uploaded.toMap();
    } on AppwriteException catch (e) {
      log.d("AppwriteException: ${e.message}");
    } catch (e) {
      log.d("Upload error: $e");
    }
    return null;
  }

  static Future<Map<String, dynamic>?> appWriteUploadFile({
    required String filePath,
    required String bucketId,
  }) async {
    try {
      final File response = await _storage.createFile(
        bucketId: bucketId,
        fileId: ID.unique(),
        file: InputFile.fromPath(path: filePath),
        permissions: [
          Permission.read(Role.any()),
          Permission.write(Role.any()),
        ],
      );
      return response.toMap();
    } catch (e) {
      log.d('Upload error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> appWriteUpdateUploadFile({
    required String filePath,
    required String bucketId,
    required String fileId,
  }) async {
    try {
      await _storage.deleteFile(
        bucketId: bucketId,
        fileId: fileId,
      );

      final File response = await _storage.createFile(
        bucketId: bucketId,
        fileId: fileId,
        file: InputFile.fromPath(
          path: filePath,
        ),
        permissions: [
          Permission.read(Role.any()),
          Permission.write(Role.any()),
        ],
      );
      return response.toMap();
    } catch (e) {
      log.d('Upload error: $e');
      return null;
    }
  }

  static Future<bool> updateFile() async {
    try {
      await _storage.updateFile(
        bucketId: 'bucketId',
        fileId: 'fileId',
      );
      return true;
    } catch (e) {
      log.d(e);
      return false;
    }
  }

  static Future<bool> deleteFile() async {
    try {
      await _storage.deleteFile(
        fileId: 'fileId',
        bucketId: 'bucketId',
      );
      return true;
    } catch (e) {
      log.d(e);
      return false;
    }
  }

  // appwrite_service.dart

  static Future<Map<String, dynamic>?> getUserProfileByUserId(
      String userId) async {
    try {
      final result = await _database.listDocuments(
        databaseId: ApiConstants.swipeDB,
        collectionId: ApiConstants.userProfileCollection,
        queries: [
          Query.equal('userId', userId),
          Query.limit(1),
        ],
      );

      if (result.total > 0) {
        return result.documents.first.data;
      }
      return null;
    } catch (e, st) {
      log.d('getUserProfileByUserId error: $e\n$st');
      return null;
    }
  }

  static Future<void> markMessagesAsRead({
    required String conversationId,
    required String userId,
  }) async {
    try {
      final result = await _database.listDocuments(
        databaseId: ApiConstants.swipeDB,
        collectionId: ApiConstants.messageCollectionId,
        queries: [
          Query.equal('conversationId', conversationId),
        ],
      );

      for (final doc in result.documents) {
        final data = doc.data;
        final readBy =
            (data['readBy'] as List?)?.map((e) => e.toString()).toList() ?? [];

        // Only add if user not already there
        if (!readBy.contains(userId)) {
          readBy.add(userId);
          await _database.updateDocument(
            databaseId: ApiConstants.swipeDB,
            collectionId: ApiConstants.messageCollectionId,
            documentId: doc.$id,
            data: {'readBy': readBy},
          );
        }
      }
    } catch (e, st) {
      log.e('markMessagesAsRead error: $e\n$st');
    }
  }

  // ----------------------------
  // 🟣 Presence (per-user doc)
  // ----------------------------
  static RealtimeSubscription? _presenceSub;
  static Timer? _presencePing;

  /// Upsert my presence doc (docId = myUserId) and ping periodically.
  static Future<void> presenceOn({
    required String myUserId,
    required String conversationId,
    Duration ttl = const Duration(seconds: 35),
    Duration pingEvery = const Duration(seconds: 25),
  }) async {
    Future<void> upsert(int nowMs, int expMs) async {
      try {
        await _database.updateDocument(
          databaseId: ApiConstants.swipeDB,
          collectionId: ApiConstants.presencesCollectionId,
          documentId: myUserId,
          data: {
            'userId': myUserId,
            'conversationId': conversationId,
            'lastSeen': nowMs,
            'expiresAt': expMs,
          },
        );
      } on AppwriteException {
        await _database.createDocument(
          databaseId: ApiConstants.swipeDB,
          collectionId: ApiConstants.presencesCollectionId,
          documentId: myUserId,
          data: {
            'userId': myUserId,
            'conversationId': conversationId,
            'lastSeen': nowMs,
            'expiresAt': expMs,
          },
          permissions: [
            Permission.read(Role.any()),
            Permission.update(Role.user(myUserId)),
            Permission.write(Role.user(myUserId)),
          ],
        );
      }
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    await upsert(now, now + ttl.inMilliseconds);

    _presencePing?.cancel();
    _presencePing = Timer.periodic(pingEvery, (_) async {
      final ts = DateTime.now().millisecondsSinceEpoch;
      try {
        await _database.updateDocument(
          databaseId: ApiConstants.swipeDB,
          collectionId: ApiConstants.presencesCollectionId,
          documentId: myUserId,
          data: {
            'lastSeen': ts,
            'expiresAt': ts + ttl.inMilliseconds,
          },
        );
      } catch (_) {}
    });
  }

  static Future<void> presenceOff({
    required String myUserId,
    bool markOffline = true,
  }) async {
    _presencePing?.cancel();
    _presencePing = null;

    if (markOffline) {
      final ts = DateTime.now().millisecondsSinceEpoch;
      try {
        await _database.updateDocument(
          databaseId: ApiConstants.swipeDB,
          collectionId: ApiConstants.presencesCollectionId,
          documentId: myUserId,
          data: {
            'lastSeen': ts,
            'expiresAt': ts - 1,
          },
        );
      } catch (_) {}
    }
  }

  /// Subscribe to another user's presence doc.
  static void subscribeToOtherPresence({
    required String otherUserId,
    required void Function(Map<String, dynamic> data) onChange,
  }) {
    _presenceSub?.close();
    final channel =
        'databases.${ApiConstants.swipeDB}.collections.${ApiConstants.presencesCollectionId}.documents.$otherUserId';
    _presenceSub = realtime.subscribe([channel]);
    _presenceSub!.stream.listen((event) {
      onChange(event.payload);
    });
  }

  static void unsubscribeOtherPresence() {
    _presenceSub?.close();
    _presenceSub = null;
  }

  static Future<Map<String, dynamic>?> getPresenceOnce(String userId) async {
    try {
      final doc = await _database.getDocument(
        databaseId: ApiConstants.swipeDB,
        collectionId: ApiConstants.presencesCollectionId,
        documentId: userId,
      );
      return doc.data;
    } catch (_) {
      return null;
    }
  }
}
