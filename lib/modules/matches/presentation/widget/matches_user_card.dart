import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/assets_managment.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/utils/hex_color.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/modules/chat/domain/chat_room.dart';
import 'package:swipe/modules/chat/domain/states/presence_state.dart';
import 'package:swipe/modules/chat/presentation/chat_main/view/chat_views_exporter.dart';
import 'package:swipe/modules/matches/models/match_response.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

class MatchesUserCard extends ConsumerWidget {
  final MatchInfo matchInfo;
  const MatchesUserCard({super.key, required this.matchInfo});

  int? _computeAge(DateTime? dob) {
    if (dob == null) return null;
    final now = DateTime.now();
    int age = now.year - dob.year;
    final hasHadBirthdayThisYear = (now.month > dob.month) ||
        (now.month == dob.month && now.day >= dob.day);
    if (!hasHadBirthdayThisYear) age -= 1;
    return age;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final UserDetail? detail = matchInfo.userDetail;

    final String imageUrl = (detail?.profileImg?.trim().isNotEmpty ?? false)
        ? HelperFunctions.getFileUrl(
            fileId: detail!.profileImg!.trim(),
            bucketId: ApiConstants.profileBucketId,
          )
        : '';

    final String displayName = (detail?.name?.trim().isNotEmpty ?? false)
        ? detail!.name!.trim()
        : 'Swipe User';

    final int? age = _computeAge(detail?.dateOfBirth);

    final String city =
        (detail?.city?.trim().isNotEmpty ?? false) ? detail!.city!.trim() : '—';

    final double? matchPct = matchInfo.matchPercentage;
    final String matchLabel =
        matchPct != null ? '${matchPct.toStringAsFixed(0)}% Match' : 'Match';

    return GestureDetector(
      onTap: () {
        final userId = detail?.id;
        if (matchInfo.matchId != null && userId != null && userId.isNotEmpty) {
          ref
              .read(profileViewModelProvider.notifier)
              .fetchOtherProfile(userId: userId);
        }
      },
      onLongPressStart: (details) {
        _showPopupMenu(context, ref, details.globalPosition);
      },
      child: Skeleton.unite(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Stack(
            children: [
              imageUrl.isNotEmpty
                  ? SwipeImageWidget(
                      imageUrl: detail?.profileImg,
                      allowFullScreen: true,
                    )
                  : SizedBox(
                      height: 20.h,
                      child: Center(
                        child: SvgPicture.asset(
                          AppImage.imagePlaceHolder,
                          height: 20.h,
                        ),
                      ),
                    ),

              // Gradient overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        HexColor("#32174C").withValues(alpha: .8),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // Match % pill
              Positioned(
                top: 0,
                left: 30.w,
                right: 30.w,
                child: Container(
                  padding: EdgeInsets.only(bottom: 5.h, top: 6.h),
                  decoration: BoxDecoration(
                    color: HexColor('#D1A8EE'),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(20.r),
                      bottomRight: Radius.circular(20.r),
                    ),
                  ),
                  child: CustomText(
                    text: matchLabel,
                    size: 12.sp,
                    isCenter: true,
                    weight: FontWeight.w600,
                    color: context.whiteColor,
                  ),
                ),
              ),

              // Name, age, city, online dot
              Positioned(
                left: 10.w,
                bottom: 20.h,
                right: 10.w,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomText(
                          text:
                              age != null ? '$displayName, $age' : displayName,
                          size: 18.sp,
                          weight: FontWeight.w700,
                          color: context.whiteColor,
                        ),
                        SizedBox(width: 8.w),
                        _PresenceDot(
                          userId: detail?.id ?? '',
                        )
                      ],
                    ),
                    SizedBox(height: 4.h),
                    CustomText(
                      text: city.toUpperCase(),
                      size: 12.sp,
                      weight: FontWeight.w500,
                      color: context.whiteColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showPopupMenu(
    BuildContext context,
    WidgetRef ref,
    Offset position,
  ) async {
    final selected = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx + 1,
        position.dy + 1,
      ),
      items: const [
        PopupMenuItem(value: 'View Profile', child: Text('View Profile')),
        PopupMenuItem(value: 'Unmatch', child: Text('Unmatch')),
        PopupMenuItem(value: 'Report', child: Text('Report')),
      ],
      elevation: 8,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    );

    if (selected == null) return;

    if (!context.mounted) return;

    ref.read(chatRoomProvider.notifier).handleChatMore(
          context,
          type: selected,
          matchId: matchInfo.matchId,
          reportedId: matchInfo.userDetail?.id,
        );
  }
}

class _PresenceDot extends ConsumerWidget {
  final String userId;
  const _PresenceDot({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (userId.isEmpty) {
      return const StaticDot(color: Colors.grey);
    }
    final presence = ref.watch(presenceProvider(userId));
    return StaticDot(
      color: presence.online ? const Color(0xFF13E398) : Colors.grey,
    );
  }
}
