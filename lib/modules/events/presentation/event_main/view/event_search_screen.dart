import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/events/data/event_view_model.dart';
import 'package:swipe/modules/events/data/model/event_model_res.dart';
import 'package:swipe/modules/events/presentation/event_main/view_model/search_provider.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/events_widget_exporter.dart';

class EventSearchScreen extends HookConsumerWidget {
  const EventSearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    /// ✅ Use eventsViewModelProvider (same as EventMainView)
    final viewModelState = ref.watch(eventsViewModelProvider);
    final eventNotifier = ref.read(eventsViewModelProvider.notifier);

    final searchTextCtrl = useTextEditingController();
    final searchState = ref.watch(searchProvider);
    final searchNotifier = ref.read(searchProvider.notifier);

    final isLoading = viewModelState.isLoading;
    final events = viewModelState.list;

    final debounceTimer = useRef<Timer?>(null);
    final recentSearches = useState<List<String>>([]);

    /// 🔎 Debounced Search Input
    void handleSearch(String value) {
      debounceTimer.value?.cancel();
      debounceTimer.value = Timer(const Duration(milliseconds: 400), () {
        searchNotifier.updateState({"searchQuery": value});
        if (value.isNotEmpty && !recentSearches.value.contains(value)) {
          recentSearches.value = [...recentSearches.value, value];
        }
      });
    }

    void clearSearch() {
      searchTextCtrl.clear();
      searchNotifier.updateState({"searchQuery": ""});
    }

    void clearAllHistory() {
      recentSearches.value = [];
    }

    /// 📌 Local Filtering
    final filteredEvents = useMemoized(() {
      var filtered = events;
      if (searchState.activeTab == "Free") {
        filtered =
            filtered.where((e) => e.type?.toLowerCase() == "free").toList();
      } else if (searchState.activeTab == "Paid") {
        filtered =
            filtered.where((e) => e.type?.toLowerCase() == "paid").toList();
      }

      if (searchState.searchQuery.isNotEmpty) {
        final q = searchState.searchQuery.toLowerCase();
        filtered = filtered
            .where((e) =>
                (e.title ?? "").toLowerCase().contains(q) ||
                (e.description ?? "").toLowerCase().contains(q) ||
                (e.city ?? "").toLowerCase().contains(q))
            .toList();
      }
      return filtered;
    }, [events, searchState.activeTab, searchState.searchQuery]);

    useEffect(() {
      /// ✅ Trigger fetch from view model
      Future.microtask(() => eventNotifier.fetchEvents());
      return null;
    }, []);

    final isSearching = searchState.searchQuery.isNotEmpty;

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        title: const AppBarTitleText(label: "Search"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          addVerticalSpacing(AppSpacing.medium),

          /// Search Field
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: Constants.pageHorizontalPadding),
            child: SearchField(
              controller: searchTextCtrl,
              onChanged: handleSearch,
              onClear: clearSearch,
              onFilterTap: () => searchNotifier.openFilterSheet(context),
            ),
          ),

          addVerticalSpacing(AppSpacing.small),

          /// Tabs Row
          _buildTabsRow(searchState.activeTab, searchNotifier, context),

          addVerticalSpacing(AppSpacing.small),

          Expanded(
            child: isLoading
                ? Center(
                    child: RotatingImageLoader(
                      imagePath: AppImage.loader,
                      size: 30.sp,
                    ),
                  )
                : isSearching
                    ? _buildSearchResults(
                        context,
                        filteredEvents,
                        searchState.searchQuery,
                      )
                    : _buildSearchHistory(
                        context,
                        recentSearches.value,
                        clearAllHistory,
                        handleSearch,
                      ),
          ),
        ],
      ),
    );
  }

  /// History state
  Widget _buildSearchHistory(
    BuildContext context,
    List<String> searches,
    VoidCallback onClearAll,
    ValueChanged<String> onTap,
  ) {
    return Padding(
      padding:
          EdgeInsets.symmetric(horizontal: Constants.pageHorizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20.h),
          if (searches.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  text: "Search history",
                  size: 16.sp,
                  weight: FontWeight.w600,
                ),
                GestureDetector(
                  onTap: onClearAll,
                  child: CustomText(
                    text: 'Clear all',
                    size: 14.sp,
                    color: context.ashColor,
                    weight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          SizedBox(height: 20.h),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: searches
                .map(
                  (e) => GestureDetector(
                    onTap: () => onTap(e),
                    child: Chip(
                      label: CustomText(
                        text: e,
                        color: context.blackColor,
                        size: HelperFunctions.isTabletDevice(context)
                            ? 10.sp
                            : 16.sp,
                        fontFamily: "Lato",
                      ),
                      deleteIcon: SvgPicture.asset(
                        AppImage.closeIcon,
                        height: 10.h,
                        width: 10.w,
                      ),
                      // onDeleted: () => onRemove(v),
                      backgroundColor: context.whiteColor,
                      shape: StadiumBorder(
                        side: BorderSide(
                          color: Colors.transparent,
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  /// Results state
  Widget _buildSearchResults(
    BuildContext context,
    List<EventInfo> filteredEvents,
    String searchQuery,
  ) {
    if (filteredEvents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconBuilder(
              iconPath: AppImage.goalBookIcon,
              size: 75.sp,
            ),
            addVerticalSpacing(AppSpacing.small),
            CustomText(
              text: 'No result found',
              size: 16,
              weight: FontWeight.w500,
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Constants.pageHorizontalPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Results for ',
                      style: TextStyle(
                        fontFamily: "Lato",
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: context.textBlackColor,
                      ),
                    ),
                    TextSpan(
                      text: '"$searchQuery"',
                      style: TextStyle(
                        fontFamily: "Lato",
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w400,
                        color: context.ashColor,
                      ),
                    ),
                  ],
                ),
              ),
              CustomText(
                text: '(${filteredEvents.length}) - found',
                size: 14.sp,
                color: context.ashColor,
                weight: FontWeight.w400,
              ),
            ],
          ),
          addVerticalSpacing(AppSpacing.small),
          Expanded(
            child: HorizontalEventCardBuilder(
              events: filteredEvents,
              sidePadding: EdgeInsets.symmetric(vertical: AppSpacing.medium),
              isScrollable: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabsRow(
      String activeTab, SearchNotifier notifier, BuildContext context) {
    final tabs = ["All events", "Free", "Paid"];
    return Padding(
      padding:
          EdgeInsets.symmetric(horizontal: Constants.pageHorizontalPadding),
      child: Row(
        children: tabs.map((tab) {
          final selected = activeTab == tab;
          return Expanded(
            child: GestureDetector(
              onTap: () => notifier.changeTab(tab),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: selected
                          ? context.primaryColor
                          : context.ashColor.withValues(alpha: .2),
                      width: 2,
                    ),
                  ),
                ),
                child: Center(
                  child: CustomText(
                    text: tab,
                    size: 14.sp,
                    weight: selected ? FontWeight.w600 : FontWeight.w400,
                    color:
                        selected ? context.primaryColor : context.textGreyColor,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class SearchField extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final VoidCallback? onFilterTap;

  const SearchField({
    super.key,
    required this.controller,
    this.onChanged,
    this.onClear,
    this.onFilterTap,
  });

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() => _hasText = widget.controller.text.isNotEmpty);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        color: HexColor('#EBEDF1'),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          SizedBox(width: 12.w),
          Icon(Icons.search, size: 20.sp, color: Colors.black),
          Expanded(
            child: TextField(
              controller: widget.controller,
              onChanged: widget.onChanged,
              cursorColor: Colors.black,
              style: const TextStyle(color: Colors.black),
              decoration: InputDecoration(
                hintText: 'Search events...',
                hintStyle: TextStyle(
                  color: context.textGreyColor,
                  fontSize: 14.sp,
                ),
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
              ),
            ),
          ),
          GestureDetector(
            onTap: _hasText ? widget.onClear : widget.onFilterTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: _hasText
                  ? const Icon(Icons.clear, size: 20, color: Colors.black)
                  : SvgPicture.asset(AppImage.prefIcon, height: 20.h),
            ),
          ),
        ],
      ),
    );
  }
}
