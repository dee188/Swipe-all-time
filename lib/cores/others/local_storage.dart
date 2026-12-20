import 'package:hive_flutter/hive_flutter.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/conversations/data/models/all_models.dart';

class HiveStorage {
  // Base app box
  static Box<dynamic> box() => Hive.box('app_hive');
  static Box<dynamic> prefs() => Hive.box('app_hive');

  // ------------------------------------------------------
  // Track opened chat boxes manually
  static final Set<String> _openedChatBoxes = {};

  // ======================================================
  // 🔐 GENERAL APP STORAGE
  // ======================================================

  static String get accessToken =>
      box().get('accessToken', defaultValue: '') as String;
  static set accessToken(String value) => box().put('accessToken', value);

  // Sys Token
  static String get sysAuthToken =>
      box().get('sysAuth', defaultValue: '') as String;
  static set sysAuthToken(String value) => box().put('sysAuth', value);

  // Refresh Token
  static String get refreshToken =>
      box().get('refreshToken', defaultValue: '') as String;
  static set refreshToken(String value) => box().put('refreshToken', value);

  static String get fcmToken =>
      box().get('fcmToken', defaultValue: '') as String;
  static set fcmToken(String value) => box().put('fcmToken', value);

  // Device ID
  static String get deviceId =>
      box().get('deviceId', defaultValue: '') as String;
  static set deviceId(String value) => box().put('deviceId', value);

  // Device Name
  static String get deviceName =>
      box().get('deviceName', defaultValue: '') as String;
  static set deviceName(String value) => box().put('deviceName', value);

  // Session ID
  static String? get sessionId =>
      box().get('sessionId', defaultValue: '') as String?;
  static set sessionId(String? value) => box().put('sessionId', value);

  static String? get userId => box().get('userId', defaultValue: '') as String?;
  static set userId(String? value) => box().put('userId', value);

  /// get first name
  static String? get fullName =>
      box().get('fullName', defaultValue: null) as String?;

  /// save first name
  static set fullName(String? value) => box().put('fullName', value);

  /// get last name
  static String? get lastName =>
      box().get('lastName', defaultValue: null) as String?;

  /// save last name
  static set lastName(String? value) => box().put('lastName', value);

  /// get last name
  static String? get userEmail =>
      box().get('email', defaultValue: null) as String?;

  /// save user email
  static set userEmail(String? value) => box().put('email', value);

  ///profile picture
  static String get profilePicture =>
      box().get('profilePicture', defaultValue: '') as String;
  static set profilePicture(String value) => box().put('profilePicture', value);

  /// get bio data
  static String? get getBioData =>
      box().get('bioData', defaultValue: null) as String?;

  /// save bio data
  static set saveBioData(String? value) => box().put('bioData', value);

  // Is Therapist Active
  static set isActiveTherapist(bool? value) =>
      box().put('isActiveTherapist', value);
  static bool? get isActiveTherapist =>
      box().get('isActiveTherapist', defaultValue: false) as bool?;

  // Users Plan
  static String? get userPlan =>
      box().get('userPlan', defaultValue: '') as String?;
  static set userPlan(String? value) => box().put('userPlan', value);

  /// save app version
  static set appVersion(String value) => box().put('appVersion', value);
  static String get appVersion =>
      box().get('appVersion', defaultValue: '1.0.0') as String;

  /// save build number
  static set buildNumber(String value) => box().put('buildNumber', value);
  static String get buildNumber =>
      box().get('buildNumber', defaultValue: '1') as String;

  /// save location
  static set location(List<double> value) => box().put('location', value);
  static List<double> get location =>
      box().get('location', defaultValue: [0.0, 0.0]) as List<double>;

  // Username
  static String get getUsername =>
      box().get('username', defaultValue: '') as String;
  static set saveUsername(String value) => box().put('username', value);

  // Username
  static String get userDob => box().get('userDob', defaultValue: '') as String;
  static set userDob(String value) => box().put('userDob', value);

  // Is Onboarded
  static set isOnboarded(bool? value) => box().put('isOnboarded', value);
  static bool? get isOnboarded =>
      box().get('isOnboarded', defaultValue: false) as bool?;

  // Has Seen Pre-Launch Dialog
  static set hasSeenPreLaunchDialog(bool? value) =>
      box().put('hasSeenPreLaunchDialog', value);
  static bool? get hasSeenPreLaunchDialog =>
      box().get('hasSeenPreLaunchDialog', defaultValue: false) as bool?;

  static bool get isLoggedIn => accessToken.isNotEmpty;

  static Future<void> clearAllData() async {
    final retained = {
      'deviceId': HiveStorage.deviceId,
      'fcmToken': HiveStorage.fcmToken,
      'hasSeenPreLaunchDialog': HiveStorage.hasSeenPreLaunchDialog,
    };
    await box().clear();
    await prefs().clear();
    retained.forEach((key, value) => box().put(key, value));
    log.d('✅ Data cleared. Retained: $retained');
  }

  // ======================================================
  // 💬 CHAT STORAGE HELPERS
  // ======================================================

  /// Open or get a chat box for a specific conversation
  static Future<Box> openChatBox(String conversationId) async {
    final boxName = 'chat_$conversationId';

    // Keep track of opened chat boxes
    _openedChatBoxes.add(boxName);

    if (Hive.isBoxOpen(boxName)) return Hive.box(boxName);
    return await Hive.openBox(boxName);
  }

  /// Cache or update a list of messages
  static Future<void> cacheMessages(
      String conversationId, List<Message> messages) async {
    final box = await openChatBox(conversationId);
    final data = {for (final m in messages) m.id: m.toJson()};
    await box.putAll(data);
  }

  /// Get cached messages for a conversation
  static Future<List<Message>> getCachedMessages(String conversationId) async {
    final box = await openChatBox(conversationId);
    return box.values
        .map((e) => Message.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Add or update a single message
  static Future<void> addOrUpdateMessage(
      String conversationId, Message message) async {
    final box = await openChatBox(conversationId);
    await box.put(message.id, message.toJson());
  }

  /// Merge cached and new messages
  static Future<List<Message>> mergeMessages(
      String conversationId, List<Message> newMessages) async {
    final cached = await getCachedMessages(conversationId);
    final merged = {
      for (var m in cached) m.id: m,
      for (var m in newMessages) m.id: m,
    }.values.toList();
    await cacheMessages(conversationId, merged);
    return merged;
  }

  /// Clean up old messages to save space
  static Future<void> cleanupOldMessages(String conversationId,
      {int keepLast = 200}) async {
    final box = await openChatBox(conversationId);
    if (box.length > keepLast) {
      final keys = box.keys.take(box.length - keepLast).toList();
      await box.deleteAll(keys);
    }
  }

  /// ✅ Returns tracked chat box names (since Hive doesn't expose this anymore)
  static List<String> get allChatBoxes => _openedChatBoxes.toList();

  /// Optional: Get only conversation IDs (without 'chat_' prefix)
  static List<String> get allChatIds =>
      _openedChatBoxes.map((b) => b.replaceFirst('chat_', '')).toList();
// ======================================================
// 👤 Chat User Cache (Improved)
// ======================================================

  /// Cache a chat user's minimal info for faster access.
  static Future<void> cacheChatUser(
    String id,
    String name,
    String avatar, {
    DateTime? cachedAt,
  }) async {
    if (id.isEmpty) return;
    final data = {
      'name': name.trim(),
      'avatar': avatar.trim(),
      'cachedAt': (cachedAt ?? DateTime.now()).millisecondsSinceEpoch,
    };
    try {
      await box().put('chat_user_$id', data);
    } catch (e) {
      // ignore write errors silently but log if needed
      log.d('⚠️ Failed to cache chat user [$id]: $e');
    }
  }

  /// Retrieve cached chat user info if available and fresh.
  /// Optionally include [maxAge] to avoid using stale entries.
  static Map<String, String>? getCachedChatUser(
    String id, {
    Duration maxAge = const Duration(days: 7),
  }) {
    if (id.isEmpty) return null;

    final data = box().get('chat_user_$id');
    if (data is! Map) return null;

    final cachedAtMs = data['cachedAt'] is int ? data['cachedAt'] as int : 0;
    if (cachedAtMs > 0) {
      final cachedAt = DateTime.fromMillisecondsSinceEpoch(cachedAtMs);
      if (DateTime.now().difference(cachedAt) > maxAge) {
        // Cached data expired — discard
        box().delete('chat_user_$id');
        return null;
      }
    }

    final name = (data['name'] ?? '').toString().trim();
    final avatar = (data['avatar'] ?? '').toString().trim();

    if (name.isEmpty && avatar.isEmpty) return null;

    return {'name': name, 'avatar': avatar};
  }
}
