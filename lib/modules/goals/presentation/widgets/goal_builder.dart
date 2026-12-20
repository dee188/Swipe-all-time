import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/route/deep_link_request_model.dart';
import 'package:swipe/config/route/deep_link_service.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/goals/domain/model/goals.dart';
import 'package:swipe/modules/goals/domain/view_model/goal_view_model.dart';
import 'package:swipe/modules/goals/domain/view_model/goals_provider.dart';
import 'package:swipe/modules/goals/presentation/components/empty_goal_box.dart';
import 'package:swipe/modules/goals/presentation/components/join_goal_screen.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

class GoalBuilder extends HookConsumerWidget {
  final bool isTherapist;
  const GoalBuilder({super.key, required this.isTherapist});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(goalsProvider.notifier);
    final state = ref.watch(goalsViewModelProvider);
    final goalsVm = ref.read(goalsViewModelProvider.notifier);

    final searchCtrl = useTextEditingController();
    final searchQuery = useState('');
    final debounceTimer = useRef<Timer?>(null);

    final fakeGoals = List.generate(
      4,
      (i) => GoalsDocument(
        id: "fake-$i",
        title: "Loading goal...",
        description: "Loading description...",
        participantsCount: 0,
      ),
    );

    // Initial fetch
    useEffect(() {
      Future.microtask(() async {
        await goalsVm.fetchGoals();

        final goals = state.goals?.documents ?? [];
        if (goals.isNotEmpty) {
          final firstGoalId = goals.first.id;
          if (firstGoalId != null && firstGoalId.isNotEmpty) {
            await goalsVm.fetchGoalMembers(goalId: firstGoalId);
          }
        }
      });
      return null;
    }, const []);

    // Safe fallbacks
    final goals = state.goals?.documents ?? [];
    final isLoading = state.isLoading;
    final isInitialLoading = isLoading && goals.isEmpty;
    final isEmpty = !isLoading && goals.isEmpty;

    // ✅ Local search filter
    final filteredGoals = useMemoized(() {
      if (searchQuery.value.isEmpty) return goals;
      return goals
          .where((g) =>
              (g.title ?? '')
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()) ||
              (g.description ?? '')
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()))
          .toList();
    }, [goals, searchQuery.value]);

    Future<void> refreshView() async {
      await goalsVm.fetchGoals(
        query:
            searchQuery.value.trim().isEmpty ? null : searchQuery.value.trim(),
      );
      if (state.goals?.documents?.isNotEmpty ?? false) {
        final firstGoalId = state.goals!.documents!.first.id;
        if (firstGoalId != null && firstGoalId.isNotEmpty) {
          await goalsVm.fetchGoalMembers(goalId: firstGoalId);
        }
      }
    }

    void clearSearch() {
      searchCtrl.clear();
      searchQuery.value = '';
    }

    if (isEmpty && isTherapist) {
      return EmptyGoalBox();
    }

    return Scaffold(
      body: RefreshIndicator(
        color: context.primaryColor,
        backgroundColor: context.whiteColor,
        onRefresh: refreshView,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  addVerticalSpacing(20),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    child: SearchField(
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
                  ),
                  addVerticalSpacing(25),
                ],
              ),
            ),
            if (isInitialLoading)
              SliverList.separated(
                itemCount: fakeGoals.length,
                separatorBuilder: (_, __) => addVerticalSpacing(14),
                itemBuilder: (_, index) {
                  return Skeletonizer(
                    enabled: true,
                    child: GoalsItemBox(
                      isTherapist: isTherapist,
                      goal: fakeGoals[index],
                    ),
                  );
                },
              )
            else if (filteredGoals.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyGoalState(
                  onRefresh: refreshView,
                  showRefreshButton: searchQuery.value.isEmpty,
                ),
              )
            else
              SliverList.separated(
                itemCount: filteredGoals.length,
                separatorBuilder: (_, __) => addVerticalSpacing(14),
                itemBuilder: (_, index) {
                  final goal = filteredGoals[index];

                  if (isTherapist) {
                    return Dismissible(
                      key: ValueKey(goal.id ?? index),
                      direction: DismissDirection.endToStart,
                      dragStartBehavior: DragStartBehavior.start,
                      background: Container(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        alignment: Alignment.centerRight,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: const Icon(
                          CupertinoIcons.trash,
                          color: Colors.white,
                        ),
                      ),
                      confirmDismiss: (direction) async {
                        notifier.openDeleteDialog(context, goal.id!);
                        return false; // prevent auto-remove
                      },
                      child: GestureDetector(
                        onTap: () {
                          Get.toNamed(
                            Routes.goalDetailsScreen,
                            arguments: {'goalId': goal.id},
                          );
                        },
                        child: GoalsItemBox(
                          isTherapist: isTherapist,
                          goal: goal,
                        ),
                      ),
                    );
                  }
                  return Dismissible(
                    key: ValueKey(goal.id ?? index),
                    direction: DismissDirection.endToStart,
                    dragStartBehavior: DragStartBehavior.start,
                    background: Container(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      alignment: Alignment.centerRight,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: const Icon(
                        CupertinoIcons.trash,
                        color: Colors.white,
                      ),
                    ),
                    confirmDismiss: (direction) async {
                      notifier.openDeleteDialog(context, goal.id!);
                      return false; // prevent auto-remove
                    },
                    child: GestureDetector(
                      onTap: () {
                        Get.toNamed(
                          Routes.goalDetailsScreen,
                          arguments: {'goalId': goal.id},
                        );
                      },
                      child: GoalsItemBox(
                        isTherapist: isTherapist,
                        goal: goal,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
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
                color: Colors.black, // ✅ Black text
              ),
              decoration: InputDecoration(
                hintText: 'Search Goals...',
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
                  : SvgPicture.asset(AppImage.prefIcon, height: 20.h),
            ),
          ),
        ],
      ),
    );
  }
}

class GoalsItemBox extends ConsumerWidget {
  final bool isTherapist;
  final GoalsDocument goal;
  const GoalsItemBox({
    super.key,
    required this.isTherapist,
    required this.goal,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileViewModelProvider);
    final profileInfo = profileState.profileDetails;

    // Prefer the goal's image; fallback to first profile image; else empty string.
    final profileImage =
        (goal.profileImg ?? (profileInfo?.images?.firstOrNull ?? ''))
            .toString();
    final hasProfileImage = profileImage.isNotEmpty;

    final userId = HiveStorage.userId;
    final isMe = userId == goal.userId;
    final isTablet = HelperFunctions.isTabletDevice(context);

    // Build a tiny "participants" avatar stack from the single URL we have.
    // If you later have a real members list, replace this with those image URLs.
    final joined = goal.participantsCount ?? 0;
    final List<String> joinedAvatars =
        hasProfileImage ? <String>[profileImage] : const <String>[];

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: 16.h,
        horizontal: 16.w,
      ),
      decoration: BoxDecoration(
        color: context.whiteColor,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: context.ashColor.withValues(alpha: .2),
          width: .5.w,
        ),
        boxShadow: [
          BoxShadow(
            color: context.ashColor.withValues(alpha: .02),
            blurRadius: 5,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // avatar + share
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    width: 1.w,
                    color: HexColor('#FFCEF7'),
                  ),
                  shape: BoxShape.circle,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      width: 1.w,
                      color: HexColor('#BC16F6'),
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 20.r,
                    backgroundColor: hasProfileImage
                        ? context.borderColor
                        : context.backgroundColor,
                    child: ClipOval(
                      child: hasProfileImage
                          ? SwipeImageWidget(
                              imageUrl: profileImage,
                              allowFullScreen: true,
                              usePlaceholder: true,
                            )
                          : SizedBox(
                              height: 20.h,
                              child: Center(
                                child: SvgPicture.asset(
                                  AppImage.imagePlaceHolder,
                                  height: 10.h,
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () async {
                  try {
                    // 🟣 Show loader overlay
                    HelperFunctions.showPageLoader(context);

                    // 🧩 Create deep link request
                    final request = DeepLinkRequestModel(
                      id: goal.id ?? '',
                      type: 'GOAL',
                      title: goal.title ?? 'Swipe Goal',
                      description: goal.description ?? 'Join me on this goal!',
                      imageUrl: goal.profileImg, // optional image if available
                    );

                    // 🪄 Generate and share via Branch
                    await DeepLinkingHandler.shareLink(
                      context,
                      request: request,
                    );

                    // ✅ Close loader
                    Get.close(1);
                  } catch (e, s) {
                    Get.close(1);
                    log.e('Error sharing goal: $e', stackTrace: s);
                    ToastNotification.showSimpleNotification(
                      title: 'Failed to share goal. Please try again.',
                    );
                  }
                },
                child: SvgPicture.asset(
                  AppImage.newShareIcon,
                  height: 20.h,
                  colorFilter: ColorFilter.mode(
                    context.textGreyColor,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ],
          ),
          addVerticalSpacing(8),
          // date range
          if (goal.startDate != null || goal.endDate != null)
            Text(
              _dateRange(goal.startDate, goal.endDate),
              style: TextStyle(
                fontSize: 12.sp,
                fontFamily: 'Lato',
                color: HexColor('#A786BE'),
                fontWeight: FontWeight.w400,
              ),
            ),
          addVerticalSpacing(6),
          // title
          Text(
            goal.title ?? "",
            style: TextStyle(
              fontSize: isTablet ? 16.sp : 18.sp,
              fontFamily: "Lato",
              fontWeight: FontWeight.w600,
              color: context.textBlackColor,
            ),
          ),
          addVerticalSpacing(6),
          // description
          Text(
            goal.description ?? "",
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              height: 1.35,
              fontFamily: "Lato",
              color: context.ashColor,
              fontWeight: FontWeight.w300,
              fontSize: isTablet ? 12.sp : 14.sp,
            ),
          ),
          addVerticalSpacing(14),
          // joined row + edit button
          Row(
            children: [
              _AvatarStack(
                urls: joinedAvatars.take(3).toList(),
              ),
              SizedBox(width: 8.w),
              Text(
                joined > 0 ? "+ Joined" : "+ Be the first",
                style: TextStyle(
                  color: context.primaryColor,
                  fontSize: 13.sp,
                  fontFamily: 'Lato',
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              PillButton(
                label: isMe ? 'Edit' : 'Join',
                onTap: () {
                  if (isMe) {
                    Get.toNamed(
                      Routes.createGoalScreen,
                      arguments: {"mode": "edit", "goal": goal},
                    );
                  } else {
                    Get.to(
                      () => GoalJoinedScreen(
                        goal: goal,
                        participants: ["https://placekitten.com/200/200"],
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _dateRange(DateTime? a, DateTime? b) {
    final f = DateFormat("MMM dd, y");
    if (a == null && b == null) return '';
    if (a != null && b == null) return f.format(a);
    if (a == null && b != null) return f.format(b);
    return "${f.format(a!)} - ${f.format(b!)}";
  }

  String fmtInt(int v) {
    final s = v.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final fromEnd = s.length - i;
      buf.write(s[i]);
      if (fromEnd > 1 && fromEnd % 3 == 1) buf.write(',');
    }
    return buf.toString();
  }
}

class _AvatarStack extends StatelessWidget {
  final List<String> urls;
  const _AvatarStack({required this.urls});

  @override
  Widget build(BuildContext context) {
    final size = 30.w;
    return SizedBox(
      width: urls.isEmpty ? size : size + (urls.length - 1) * (size * .6),
      height: size,
      child: Stack(
        children: [
          for (int i = 0; i < urls.length; i++)
            Positioned(
              left: i * size * .4,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    width: 1.w,
                    color: HexColor('#FFCEF7'),
                  ),
                  shape: BoxShape.circle,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      width: 1.w,
                      color: HexColor('#BC16F6'),
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: size / 3,
                    backgroundColor: context.whiteColor,
                    child: ClipOval(
                      child: SwipeImageWidget(
                        imageUrl: urls[i],
                        allowFullScreen: true,
                        usePlaceholder: true,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (urls.isEmpty)
            CircleAvatar(
              radius: size / 2,
              backgroundColor: context.backgroundColor,
              child: Icon(
                Icons.person,
                color: context.textGreyColor,
                size: size * .4,
              ),
            ),
        ],
      ),
    );
  }
}
