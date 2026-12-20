import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/therapist_view_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/discover_therapist_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/components/discover_listing.dart';

class TherapyMainView extends HookConsumerWidget {
  const TherapyMainView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(therapistsViewModelProvider.notifier);
    final state = ref.watch(therapistsViewModelProvider);
    final therapists = state.therapists;
    final loading = state.isDiscovering;

    final searchCtrl = useTextEditingController();
    final searchQuery = useState('');
    final debounceTimer = useRef<Timer?>(null);

    Future<void> refreshView() async {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifier.discoverTherapists();
      });
    }

    /// ✅ Filter therapists locally based on searchQuery
    final filteredTherapists = useMemoized(() {
      if (searchQuery.value.isEmpty) return therapists;
      return therapists
          .where((t) =>
              t.fullName
                  ?.toLowerCase()
                  .contains(searchQuery.value.toLowerCase()) ??
              false)
          .toList();
    }, [therapists, searchQuery.value]);

    void clearSearch() {
      searchCtrl.clear();
      searchQuery.value = '';
    }

    return SafeArea(
      child: RefreshIndicator(
        color: context.primaryColor,
        backgroundColor: context.whiteColor,
        onRefresh: refreshView,
        child: CustomScrollView(
          slivers: [
            // ─── Header Section ───────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Constants.pageHorizontalPadding,
                  vertical: 20.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    addVerticalSpacing(10),

                    /// ✅ Search field with debounce + clear button
                    SearchField(
                      controller: searchCtrl,
                      onChanged: (value) {
                        debounceTimer.value?.cancel();
                        debounceTimer.value =
                            Timer(const Duration(milliseconds: 300), () {
                          searchQuery.value = value;
                        });
                      },
                      onClear: clearSearch,
                    ),

                    addVerticalSpacing(18),

                    // ─ Banner
                    Container(
                      width: 1.sw,
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: HexColor("#BC97D6"),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomText(
                                  text: "Self-help Library",
                                  size: 20.sp,
                                  weight: FontWeight.w700,
                                  color: context.whiteColor,
                                ),
                                addVerticalSpacing(6),
                                CustomText(
                                  text:
                                      "A curated collection of practical tools, resources, and guides designed to support your personal growth, emotional well-being, and mental clarity—anytime you need it.",
                                  size: 12.sp,
                                  weight: FontWeight.w600,
                                  color: context.whiteColor,
                                ),
                                addVerticalSpacing(15),
                                GestureDetector(
                                  onTap: () {
                                    Get.toNamed(Routes.selfHelpLibraryPage);
                                  },
                                  child: Container(
                                    width: 1.sw * .3,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 20.w,
                                      vertical: 5.h,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: context.primaryColor,
                                      borderRadius: BorderRadius.circular(30.r),
                                    ),
                                    child: Text(
                                      "Explore",
                                      style: TextStyle(
                                        color: context.whiteColor,
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SvgPicture.asset(AppImage.gotOfferIcon),
                        ],
                      ),
                    ),
                    addVerticalSpacing(25),
                  ],
                ),
              ),
            ),

            // ─── Therapist Cards (SliverList) ─────────────────
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: Constants.pageHorizontalPadding,
              ),
              sliver: loading
                  ? SliverToBoxAdapter(
                      child: Skeletonizer(
                        enabled: true,
                        child: VerticalTherapistCardBuilder(
                          therapists: therapists,
                        ),
                      ),
                    )
                  : filteredTherapists.isEmpty
                      ? const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: CustomText(text: "No therapists found"),
                          ),
                        )
                      : SliverList.separated(
                          itemCount: filteredTherapists.length,
                          itemBuilder: (_, i) => TherapistCardVerticalBox(
                            therapist: filteredTherapists[i],
                          ),
                          separatorBuilder: (_, __) =>
                              addVerticalSpacing(AppSpacing.medium),
                        ),
            ),
            SliverToBoxAdapter(child: addVerticalSpacing(20)),
          ],
        ),
      ),
    );
  }
}

class VerticalTherapistCardBuilder extends StatelessWidget {
  final List<DiscoverTherapistList> therapists;
  const VerticalTherapistCardBuilder({super.key, required this.therapists});

  @override
  Widget build(BuildContext context) {
    if (therapists.isEmpty) {
      return const Center(child: CustomText(text: "No therapists found"));
    }

    return SizedBox(
      height: 1.sh,
      child: ListView.separated(
        scrollDirection: Axis.vertical,
        padding: const EdgeInsets.symmetric(
            horizontal: Constants.pageHorizontalPadding),
        itemBuilder: (_, i) =>
            TherapistCardVerticalBox(therapist: therapists[i]),
        separatorBuilder: (_, __) => addHorizontalSpacing(AppSpacing.medium),
        itemCount: therapists.length,
      ),
    );
  }
}

class SearchField extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  const SearchField({
    required this.controller,
    this.onChanged,
    this.onClear,
    super.key,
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
    setState(() {
      _hasText = widget.controller.text.isNotEmpty;
    });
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
          SvgPicture.asset(
            AppImage.searchIcon,
            height: 20.h,
          ),
          Expanded(
            child: TextField(
              controller: widget.controller,
              onChanged: widget.onChanged,
              cursorColor: Colors.black,
              style: const TextStyle(
                color: Colors.black,
              ),
              decoration: InputDecoration(
                hintText: 'Search',
                hintStyle: TextStyle(
                  color: context.textGreyColor,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 10.w,
                  vertical: 8.h,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: _hasText ? widget.onClear : null,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: _hasText
                  ? const Icon(Icons.clear, size: 20, color: Colors.black)
                  : SvgPicture.asset(
                      AppImage.prefIcon,
                      height: 20.h,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
