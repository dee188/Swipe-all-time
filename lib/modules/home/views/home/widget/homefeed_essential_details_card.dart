import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/models/profile_details_model.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/home/data/model/home_feed_model.dart';
import 'package:swipe/modules/matches/presentation/widget/matches_widget_exporter.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

class HomeFeedEssentialsDetailsCard extends ConsumerWidget {
  final HomeFeedProfileInfo matchInfo;

  const HomeFeedEssentialsDetailsCard({
    super.key,
    required this.matchInfo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metadata = matchInfo.metadata;
    if (metadata == null) return const SizedBox.shrink();

    // --- Decode images safely ---
    List<dynamic> imageData = [];
    try {
      if (metadata.images != null && metadata.images!.isNotEmpty) {
        imageData = jsonDecode(metadata.images!);
      }
    } catch (_) {
      imageData = [];
    }

    // --- Decode prompts safely ---
    List<dynamic> promptsData = [];
    try {
      if (metadata.prompts != null && metadata.prompts!.isNotEmpty) {
        promptsData = jsonDecode(metadata.prompts!);
      }
    } catch (_) {
      promptsData = [];
    }

    // --- Prepare image URLs ---
    final List<String> images = imageData
        .whereType<Map<String, dynamic>>()
        .map((e) => HelperFunctions.getFileUrl(
              fileId: e["fileId"] ?? '',
              bucketId: ApiConstants.profileBucketId,
            ))
        .toList();

    // --- Prepare prompts ---
    final List<Collections> prompts = promptsData
        .whereType<Map<String, dynamic>>()
        .map(Collections.fromJson)
        .toList();

    log.d(
      'THIS IS Prompts:${images.first}, ${prompts.length}, images: ${images.length}',
    );

    // --- Handle looping: always show one prompt under each image ------------
    final int itemCount = images.isNotEmpty
        ? images.length
        : (prompts.isNotEmpty ? prompts.length : 0);

    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, __) => addVerticalSpacing(AppSpacing.xLarge),
      itemBuilder: (ctx, index) {
        final image = index < images.length ? images[index] : '';
        // Loop through prompts if there are fewer prompts than images
        final prompt =
            prompts.isNotEmpty ? prompts[index % prompts.length] : null;

        return ProfileDetailsImageSessionBox(
          index: index,
          userId: metadata.userId ?? '',
          image: image,
          prompt: prompt,
        );
      },
    );
  }
}

class ProfileDetailsImageSessionBox extends ConsumerWidget {
  final int index;
  final String image;
  final Collections? prompt;
  final String? userId;

  const ProfileDetailsImageSessionBox({
    super.key,
    required this.index,
    required this.image,
    this.prompt,
    this.userId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appUserId = HiveStorage.userId ?? '';
    final bool isMe = userId == appUserId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- IMAGE CARD -----------------------------------------------------
        if (image.isNotEmpty)
          Stack(
            children: [
              GestureDetector(
                onTap: () {
                  if (isMe) return;
                  ref
                      .read(profileViewModelProvider.notifier)
                      .openPromptCommentDialog(
                        context,
                        type: "image",
                        imageUrl: image,
                        index: index,
                      );
                },
                child: Container(
                  width: context.deviceWidth,
                  height: HelperFunctions.isTabletDevice(context) ? 320 : 270,
                  decoration: BoxDecoration(
                    color: context.whiteColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SwipeImageWidget(
                      imageUrl: image,
                      width: double.infinity,
                    ),
                  ),
                ),
              ),
              if (!isMe)
                EssentialDetailsEventActionCard(
                  onTapped: () {
                    HapticFeedback.lightImpact();
                    // ref.read(homeFeedProvider.notifier).likeUser(
                    //       likedUserId: userId!,
                    //       action: "Pass",
                    //       matchPercentage: 0.0,
                    //       feature: "prompt_image",
                    //     );
                  },
                ),
            ],
          ),

        // --- PROMPT CARD ----------------------------------------------------
        if (prompt != null &&
            (prompt?.promptQuestion?.isNotEmpty ?? false) &&
            (prompt?.promptAnswer?.isNotEmpty ?? false)) ...[
          addVerticalSpacing(AppSpacing.large),
          GestureDetector(
            onTap: () {
              if (isMe) return;
              ref
                  .read(profileViewModelProvider.notifier)
                  .openPromptCommentDialog(
                    context,
                    type: "prompt",
                    promptInfo: prompt,
                    index: index,
                  );
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.large,
                vertical: AppSpacing.medium,
              ),
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: context.whiteColor,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: prompt?.promptQuestion ?? "",
                    fontFamily: "Lato",
                    color: context.textGreyColor,
                    weight: FontWeight.w500,
                  ),
                  CustomText(
                    text: prompt?.promptAnswer ?? "",
                    fontFamily: "Lato",
                    color: context.blackColor,
                    size: 20.sp,
                    letterHeight: 1.3,
                    weight: FontWeight.w600,
                  ),
                  if (!isMe)
                    Align(
                      alignment: Alignment.centerRight,
                      child: ThemedImage(
                        lightImage: AppImage.doubleHeartBlackIcon,
                        darkImage: AppImage.doubleHeartWhiteIcon,
                        height: 24.h,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
