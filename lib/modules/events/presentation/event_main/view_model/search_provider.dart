import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/search_filter_box.dart';

final searchProvider =
    StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  return SearchNotifier(ref);
});

class SearchNotifier extends StateNotifier<SearchState> {
  final Ref ref;
  SearchNotifier(this.ref) : super(SearchState(activeTab: "All events"));

  void updateState(Map<String, dynamic> data) {
    state = state.copyWith(
      activeTab: data['activeTab'] ?? state.activeTab,
      searchQuery: data['searchQuery'] ?? state.searchQuery,
    );
  }

  void changeTab(String label) {
    updateState(
      {"activeTab": label},
    );
  }

  void openFilterSheet(BuildContext context) {
    showSwipeBottomSheet(
      context,
      showCloseIcon: true,
      child: SearchFilterBox(),
    );
  }

  void openSearchFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => FractionallySizedBox(
        heightFactor: 0.85,
        child: const SearchFilterBox(),
      ),
    );
  }
}

class SearchState {
  final String activeTab;
  final String searchQuery;

  SearchState({
    required this.activeTab,
    this.searchQuery = "",
  });

  SearchState copyWith({
    String? activeTab,
    String? searchQuery,
  }) {
    return SearchState(
      activeTab: activeTab ?? this.activeTab,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
