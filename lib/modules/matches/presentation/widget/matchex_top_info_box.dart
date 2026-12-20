import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/rich_text/rich_text_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/home/data/model/my_story_res.dart';
import 'package:swipe/modules/home/views/status_and_likes/data/status_provider.dart';

class MatchesTopInfoBox extends ConsumerWidget {
  final bool isMe;
  final bool isConnect;
  final StoryInfo? storyInfo;

  const MatchesTopInfoBox({
    super.key,
    this.isMe = false,
    this.isConnect = false,
    this.storyInfo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool fakeIt = isMe && storyInfo?.user?.first.id == null;
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            if (!isMe) {
              ref.read(statusProvider.notifier).updateStatus({
                "activeStory": storyInfo,
              });
              ref.read(statusProvider.notifier).addViewers(storyInfo!);
            }
            Get.toNamed(
              isMe ? Routes.myStoryScreen : Routes.myStoryDetailsScreen,
            );
          },
          child: Container(
            height: context.isSmallDevice ? 55 : 64,
            width: context.isSmallDevice ? 55 : 64,
            padding: EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              border: Border.all(
                color: HexColor("#DD88CF"),
                width: 2.w,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: Stack(
                children: [
                  if (fakeIt)
                    CircleAvatar(
                      radius: 27.r,
                      backgroundColor: context.ashColor.withValues(alpha: .4),
                    )
                  else
                    SwipeImageWidget(
                      imageUrl: storyInfo?.mediaurl ?? '',
                      height: context.isSmallDevice ? 55 : 64,
                      width: context.isSmallDevice ? 55 : 64,
                      fit: BoxFit.cover,
                    ),
                  if (isMe) ...[
                    Positioned.fill(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
                        child: Container(
                          color: Colors.white.withValues(alpha: 0.01),
                        ),
                      ),
                    ),
                    Positioned(
                      child: Center(
                        child: SvgPicture.asset(
                          AppImage.addIcon,
                          height: isConnect ? 28 : 25.68,
                          width: isConnect ? 28 : 25.68,
                          colorFilter: ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        addVerticalSpacing(AppSpacing.small),
        RichTextWidget(
          texts: [
            BaseText(
              text: isMe ? "Add Story" : "${storyInfo?.user?.first.name}",
              style: GoogleFonts.lato(
                color: context.blackColor,
                fontSize:
                    HelperFunctions.isTabletDevice(context) ? 12.sp : 14.sp,
              ),
            ),
            if (!isMe && (storyInfo?.viewCount ?? 0) > 0)
              BaseText(
                text: "${storyInfo?.viewCount}",
                style: GoogleFonts.lato(
                  color: HexColor("#DD88CF"),
                  fontWeight: FontWeight.w700,
                  fontSize: 14.sp,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
