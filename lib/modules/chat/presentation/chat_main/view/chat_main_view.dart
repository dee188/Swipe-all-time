// ChatMainView (cleaned & updated)
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/chat/domain/chat_provider.dart';
import 'package:swipe/modules/chat/presentation/chat_main/widget/chat_widgets_exporter.dart';
import 'package:swipe/modules/home/views/home/widget/home_widget_exporter.dart';
import 'package:swipe/modules/matches/view_model/match_view_model.dart';
import 'package:swipe/modules/realtime/notifiers/realtime_controller.dart';

class ChatMainView extends HookConsumerWidget {
  const ChatMainView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final genChatState = ref.watch(genChatProvider);
    final genChatVM = ref.read(genChatProvider.notifier);
    final matchesVM = ref.read(matchesViewModelProvider.notifier);

    useEffect(() {
      final uid = HiveStorage.userId?.toString();
      if (uid != null && uid.isNotEmpty && uid != 'null') {
        Future.microtask(() async {
          await genChatVM.reload();
          await matchesVM.getMatches();
          await matchesVM.getConversations(userId: uid);
        });
      }
      return () => AppWriteRealtimeController.unsubscribe();
    }, const []);

    Future<void> refreshView() async {
      final me = HiveStorage.userId?.toString();
      if (me == null || me.isEmpty || me == 'null') return;
      await genChatVM.reload();
      await matchesVM.getMatches();
      await matchesVM.getConversations(userId: me);
    }

    final convCount = genChatState.conversations?.length ?? 0;
    final isEmpty = (genChatState.conversations?.isEmpty ?? true);

    return RefreshIndicator(
      color: context.primaryColor,
      backgroundColor: context.whiteColor,
      onRefresh: refreshView,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // top spacing
          SliverToBoxAdapter(child: addVerticalSpacing(20)),

          // title row
          SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal: Constants.pageHorizontalPadding,
            ),
            sliver: const SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ChatTitle(),
                  HomeTopActions(showReload: false, showPreference: false),
                ],
              ),
            ),
          ),

          // empty state centered in the viewport
          if (isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: const Center(child: ChatRoomEmptyStateBox()),
            )
          else ...[
            // optional search box
            if (convCount > 10)
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    addVerticalSpacing(
                      HelperFunctions.isTabletDevice(context)
                          ? 12.sp
                          : AppSpacing.medium,
                    ),
                    const SwipeSearchBox(showFilter: false).paddingSymmetric(
                      horizontal: Constants.pageHorizontalPadding,
                    ),
                  ],
                ),
              ),

            // spacing
            SliverToBoxAdapter(
              child: addVerticalSpacing(
                HelperFunctions.isTabletDevice(context)
                    ? 12.sp
                    : AppSpacing.medium,
              ),
            ),

            // top row (stories / quick actions)
            const SliverToBoxAdapter(child: ChatTopRowBuilder()),

            // spacing
            SliverToBoxAdapter(
              child: addVerticalSpacing(
                HelperFunctions.isTabletDevice(context)
                    ? 12.sp
                    : AppSpacing.medium,
              ),
            ),

            // "Messages" header
            SliverToBoxAdapter(
              child: Align(
                alignment: Alignment.centerLeft,
                child: CustomText(
                  text: "Messages",
                  fontFamily: "Lato",
                  size: HelperFunctions.isTabletDevice(context) ? 13 : 18,
                  weight: FontWeight.w700,
                  color: context.textBlackColor,
                ).paddingOnly(left: Constants.pageHorizontalPadding),
              ),
            ),

            // spacing
            SliverToBoxAdapter(child: addVerticalSpacing(12)),

            // conversations list
            const SliverToBoxAdapter(child: ChatListBuilder()),
          ],
        ],
      ),
    );
  }
}

class ChatTitle extends ConsumerWidget {
  const ChatTitle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomText(
      text: "Chat",
      color: context.blackColor,
      size: HelperFunctions.isTabletDevice(context) ? 20 : 28,
      fontFamily: "Lato",
      weight: FontWeight.w700,
    );
  }
}
