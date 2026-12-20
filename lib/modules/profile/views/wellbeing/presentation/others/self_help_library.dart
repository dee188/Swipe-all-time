import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/assets_managment.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/loading_widget.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/therapist_view_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/self_help_res.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/others/self_help_details_page.dart';

/// ---------------------------------------------------------------------------
/// ENUM + EXTENSION
/// ---------------------------------------------------------------------------
enum LibraryContentType { videos, articles, audio }

extension LibraryContentTypeX on LibraryContentType {
  String get label {
    switch (this) {
      case LibraryContentType.videos:
        return 'Videos';
      case LibraryContentType.articles:
        return 'Articles';
      case LibraryContentType.audio:
        return 'Audio';
    }
  }

  String get apiKey {
    switch (this) {
      case LibraryContentType.videos:
        return 'video';
      case LibraryContentType.articles:
        return 'text';
      case LibraryContentType.audio:
        return 'audio';
    }
  }
}

/// ---------------------------------------------------------------------------
/// PAGE
/// ---------------------------------------------------------------------------
class SelfHelpLibraryPage extends ConsumerStatefulWidget {
  const SelfHelpLibraryPage({super.key});

  @override
  ConsumerState<SelfHelpLibraryPage> createState() =>
      _SelfHelpLibraryPageState();
}

class _SelfHelpLibraryPageState extends ConsumerState<SelfHelpLibraryPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(therapistsViewModelProvider.notifier).selfHelpLibrary();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(therapistsViewModelProvider);

    return Skeletonizer(
      enabled: state.isFetchingSelfHelpLibrary,
      child: Scaffold(
        backgroundColor: context.backgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.canPop(context)
                          ? Navigator.pop(context)
                          : Get.back(),
                      child: SizedBox(
                        height: 40.h,
                        width: 40.w,
                        child: Center(
                          child: SvgPicture.asset(AppImage.mainBackIcon),
                        ),
                      ),
                    ),
                    CustomText(
                      text: 'Self-help library',
                      size: HelperFunctions.isTabletDevice(context)
                          ? 20.sp
                          : 24.sp,
                      weight: FontWeight.w600,
                      color: context.blackColor,
                      fontFamily: 'Lato',
                    ),
                    SizedBox(width: 40.w),
                  ],
                ),
              ),

              // Tabs
              _LibraryTabBar(controller: _tabController),

              // Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: const [
                    _LibraryTabView(type: LibraryContentType.videos),
                    _LibraryTabView(type: LibraryContentType.articles),
                    _LibraryTabView(type: LibraryContentType.audio),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// TAB BAR
/// ---------------------------------------------------------------------------
class _LibraryTabBar extends StatelessWidget {
  final TabController controller;
  const _LibraryTabBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      alignment: Alignment.centerLeft,
      child: TabBar(
        controller: controller,
        labelPadding: EdgeInsets.zero,
        labelStyle: GoogleFonts.lato(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.lato(
          fontSize: 14.sp,
          fontWeight: FontWeight.w400,
        ),
        labelColor: context.primaryColor,
        unselectedLabelColor: context.textBlackColor.withValues(alpha: .6),
        indicatorColor: context.primaryColor,
        indicatorWeight: 2.5,
        tabs: const [
          Tab(text: 'Videos'),
          Tab(text: 'Articles'),
          Tab(text: 'Audio'),
        ],
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// TAB CONTENT
/// ---------------------------------------------------------------------------
class _LibraryTabView extends HookConsumerWidget {
  final LibraryContentType type;
  const _LibraryTabView({required this.type});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(therapistsViewModelProvider);
    final docs = state.selfHelpRes?.documents ?? [];

    final filtered = docs
        .where((d) => (d.contentType ?? '').toLowerCase() == type.apiKey)
        .toList();

    if (state.isFetchingSelfHelpLibrary) {
      return Center(
        child: LoadingWidget(
          color: context.primaryColor,
        ),
      );
    }

    if (filtered.isEmpty) {
      return Center(
        child: CustomText(
          text: 'No ${type.label.toLowerCase()} available.',
          size: 14.sp,
          color: context.textBlackColor,
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.all(16.w),
      itemCount: filtered.length,
      separatorBuilder: (_, __) => SizedBox(height: 16.h),
      itemBuilder: (_, i) {
        final doc = filtered[i];
        final imageUrl = (doc.imageUrls?.isNotEmpty ?? false)
            ? doc.imageUrls!.first
            : doc.author?.profileImg;

        return _LibraryCard(
          type: type,
          data: doc,
          imageUrl: imageUrl,
        );
      },
    );
  }
}

/// ---------------------------------------------------------------------------
/// CARD WIDGET
/// ---------------------------------------------------------------------------
class _LibraryCard extends StatelessWidget {
  final LibraryContentType type;
  final SelfHelpData data;
  final String? imageUrl;

  const _LibraryCard({
    required this.type,
    required this.data,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case LibraryContentType.videos:
        return _mediaCard(context, Icons.play_circle_fill_rounded);
      case LibraryContentType.audio:
        return _mediaCard(context, Icons.graphic_eq_rounded);
      case LibraryContentType.articles:
        return _articleCard(context);
    }
  }

  /// For videos & audio
  Widget _mediaCard(BuildContext context, IconData overlayIcon) {
    final width = 145.w;
    final height = 150.h;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: Stack(
        children: [
          _ImageFill(url: imageUrl, width: width, height: height),
          _BottomGradient(height: height),
          Positioned.fill(
            child: Align(
              alignment: Alignment.center,
              child: Icon(overlayIcon, size: 36.sp, color: Colors.white),
            ),
          ),
          Positioned(
            left: 10.w,
            bottom: 10.h,
            right: 10.w,
            child: CustomText(
              text: data.title ?? 'Untitled',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              color: Colors.white,
              size: 12.sp,
              weight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  /// For articles
  Widget _articleCard(BuildContext context) {
    final width = 1.sw;
    final height = 200.h;

    return GestureDetector(
      onTap: () => Get.to(() => SelfHelpArticleDetailPage(article: data)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Stack(
          children: [
            _ImageFill(url: imageUrl, width: width, height: height),
            _BottomGradient(height: height),
            Positioned(
              left: 10.w,
              top: 10.h,
              child: Container(
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .9),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(Icons.bookmark_border_rounded, size: 18.sp),
              ),
            ),
            Positioned(
              left: 12.w,
              right: 12.w,
              bottom: 10.h,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: data.title ?? 'Self-help Article',
                    maxLines: 2,
                    overflow: TextOverflow.clip,
                    color: Colors.white,
                    size: 16.sp,
                    weight: FontWeight.w700,
                  ),
                  addVerticalSpacing(4),
                  CustomText(
                    text: HelperFunctions.stripHtmlIfNeeded(data.content ?? '')
                        .trim()
                        .replaceAll(RegExp(r'\s+'), ' ')
                        .substring(
                            0,
                            HelperFunctions.stripHtmlIfNeeded(
                                            data.content ?? '')
                                        .length >
                                    100
                                ? 100
                                : HelperFunctions.stripHtmlIfNeeded(
                                        data.content ?? '')
                                    .length),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    color: Colors.white.withValues(alpha: .9),
                    size: 12.sp,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// IMAGE
/// ---------------------------------------------------------------------------
class _ImageFill extends StatelessWidget {
  final String? url;
  final double width;
  final double height;

  const _ImageFill({
    required this.url,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return SwipeImageWidget(
      imageUrl: url ?? '',
      usePlaceholder: true,
      allowFullScreen: false,
      fit: BoxFit.cover,
      width: width,
      height: height,
    );
  }
}

class _BottomGradient extends StatelessWidget {
  final double height;
  const _BottomGradient({required this.height});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: height * .45,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black54,
                Colors.black87,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
