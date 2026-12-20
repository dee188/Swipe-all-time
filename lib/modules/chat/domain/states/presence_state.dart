import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/appwrite_service.dart';

class PresenceState {
  final bool online;
  final DateTime? lastSeen;
  const PresenceState({this.online = false, this.lastSeen});
  PresenceState copyWith({bool? online, DateTime? lastSeen}) => PresenceState(
      online: online ?? this.online, lastSeen: lastSeen ?? this.lastSeen);
}

final presenceProvider = StateNotifierProvider.autoDispose
    .family<PresenceNotifier, PresenceState, String>((ref, otherUserId) {
  return PresenceNotifier(otherUserId);
});

class PresenceNotifier extends StateNotifier<PresenceState> {
  final String otherUserId;
  PresenceNotifier(this.otherUserId) : super(const PresenceState()) {
    // seed with current snapshot
    AppWriteServices.getPresenceOnce(otherUserId).then((data) {
      if (data != null) _apply(data);
    });
    // then realtime
    AppWriteServices.subscribeToOtherPresence(
      otherUserId: otherUserId,
      onChange: _apply,
    );
  }

  void _apply(Map<String, dynamic> data) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final lastSeenMs = int.tryParse('${data['lastSeen'] ?? 0}') ?? 0;
    final expiresMs = int.tryParse('${data['expiresAt'] ?? 0}') ?? 0;

    state = state.copyWith(
      online: expiresMs > now,
      lastSeen: lastSeenMs > 0
          ? DateTime.fromMillisecondsSinceEpoch(lastSeenMs)
          : null,
    );
  }

  @override
  void dispose() {
    AppWriteServices.unsubscribeOtherPresence();
    super.dispose();
  }
}
