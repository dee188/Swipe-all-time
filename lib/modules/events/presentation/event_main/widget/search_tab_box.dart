import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/modules/events/presentation/event_main/view_model/search_provider.dart';

class SearchTabBox extends ConsumerWidget {
  final String label;
  const SearchTabBox({
    super.key,
    required this.label,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SearchState searchState = ref.watch(searchProvider);
    bool isSelected = searchState.activeTab == label;
    return GestureDetector(
      onTap: () {
        ref.read(searchProvider.notifier).changeTab(label);
      },
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              width: 1,
              color: isSelected
                  ? context.primaryColor.withValues(alpha: .95)
                  : Colors.transparent,
            ),
          ),
        ),
        child: CustomText(
          text: label,
          color: isSelected
              ? context.primaryColor.withValues(alpha: .95)
              : context.textGreyColor,
          fontFamily: "Lato",
          weight: isSelected ? FontWeight.w700 : null,
          size: 16,
        ),
      ),
    );
  }
}

class SearchTabBarBuilder extends StatelessWidget {
  const SearchTabBarBuilder({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Expanded(
        child: SearchTabBox(
          label: "All events",
        ),
      ),
      Expanded(
        child: SearchTabBox(
          label: "Paid",
        ),
      ),
      Expanded(
        child: SearchTabBox(
          label: "Free",
        ),
      ),
    ]);
  }
}
