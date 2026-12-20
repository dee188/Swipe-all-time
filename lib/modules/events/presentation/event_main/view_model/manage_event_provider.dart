import 'package:hooks_riverpod/hooks_riverpod.dart';

final manageEventProvider =
    StateNotifierProvider<ManageEventNotifier, ManageEventState>((
  ref,
) {
  return ManageEventNotifier(ref);
});

class ManageEventNotifier extends StateNotifier<ManageEventState> {
  final Ref ref;
  ManageEventNotifier(this.ref) : super(ManageEventState());

  void updateState(Map<String, dynamic> data) {
    state = state.copyWith(
      activeTab: data["activeTab"] ?? state.activeTab,
    );
  }
}

class ManageEventState {
  final String activeTab;

  ManageEventState({
    this.activeTab = "Past Event",
  });

  ManageEventState copyWith({String? activeTab}) {
    return ManageEventState(
      activeTab: activeTab ?? this.activeTab,
    );
  }
}
