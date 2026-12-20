import 'dart:math' as math;

import 'package:hooks_riverpod/hooks_riverpod.dart';

class LocalHomeNotifier extends StateNotifier<LocalHomeState> {
  LocalHomeNotifier() : super(LocalHomeState(currentCardIndex: 0));

  void updateCount() {
    int newIndex = math.Random().nextInt(19);
    state = state.copyWith(currentCardIndex: newIndex);
  }
}

final localHomeProvider =
    StateNotifierProvider<LocalHomeNotifier, LocalHomeState>(
        (_) => LocalHomeNotifier());

class LocalHomeState {
  final int currentCardIndex;

  LocalHomeState({required this.currentCardIndex});

  LocalHomeState copyWith({int? currentCardIndex}) {
    return LocalHomeState(
        currentCardIndex: currentCardIndex ?? this.currentCardIndex);
  }
}
