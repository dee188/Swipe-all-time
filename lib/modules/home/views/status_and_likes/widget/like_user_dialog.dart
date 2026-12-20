import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/rich_text/base_text.dart';
import 'package:swipe/core/widget/rich_text/rich_text_widget.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/models/profile_details_model.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/chat/domain/chat_room.dart';
import 'package:swipe/modules/home/views/status_and_likes/data/like_provider.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

class LikesUserDialogBox extends ConsumerWidget {
  const LikesUserDialogBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final likeState = ref.watch(likeProvider);
    final List<ProfileDetailsInfo> myLikes =
        likeState.userFullDetails?.values.toList() ?? [];
    final likeIndex = likeState.activeLikeIndex ?? 0;
    return SizedBox(
      height: context.deviceHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final userInfo = myLikes[likeIndex];
          return LikeBoxItem(
            userInfo: userInfo,
          );
        },
        itemCount: myLikes.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
      ),
    );
  }
}

class LikeBoxItem extends ConsumerWidget {
  final ProfileDetailsInfo userInfo;
  const LikeBoxItem({
    super.key,
    required this.userInfo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      children: [
        Container(
          height: context.deviceHeight,
          width: context.deviceWidth,
          color: context.primaryColor,
          child: Column(
            children: [
              Expanded(
                  child: Center(
                child: Stack(
                  children: [
                    Image.asset(
                      AppImage.solarHeartIcon,
                    ).paddingOnly(right: context.deviceWidth * .17, top: 40),
                    Positioned(
                      top: 55,
                      bottom: 0,
                      right: 0,
                      left: 0,
                      child: GestureDetector(
                        onTap: () {
                          ref
                              .read(profileViewModelProvider.notifier)
                              .fetchOtherProfile(
                                  userId: userInfo.id.toString());
                        },
                        child: Center(
                            child: SwipedUserCard(
                          profileImage: userInfo.images?.first ?? '',
                        )),
                      ),
                    ),
                  ],
                ),
              )),
              Stack(
                children: [
                  Image.asset(
                    AppImage.matchDownIcon,
                  ),
                  Positioned(
                    bottom: 10,
                    left: 10,
                    right: 10,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 267,
                          child: CustomText(
                            text: "${userInfo.fullName} Likes You",
                            size: 28,
                            isCenter: true,
                            letterSpacing: -.5,
                            letterHeight: 1.2,
                            weight: FontWeight.w700,
                          ),
                        ),
                        addVerticalSpacing(AppSpacing.small),
                        SizedBox(
                          width: 207,
                          child: RichTextWidget(
                              styleForAll: GoogleFonts.lato(
                                color: HexColor("#4E4E4E"),
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                              ),
                              alignment: TextAlign.center,
                              texts: [
                                BaseText(text: "You can either like or skip ("),
                                BaseText(
                                  text: "Note: it won't shows up again",
                                  style: GoogleFonts.lato(
                                    color: Colors.black87,
                                    height: 1.2,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                BaseText(text: ") this person."),
                              ]),
                        ),
                        addVerticalSpacing(AppSpacing.large),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            SwipeButton(
                              width: 170.w,
                              text: "Like",
                              height: 45,
                              textColor: ThemeColors.textWhiteColor,
                              onClick: () {
                                ref
                                    .read(likeProvider.notifier)
                                    .handleLike(action: "Like");

                                ref
                                    .read(chatRoomProvider.notifier)
                                    .createDefaultChat(userId: userInfo.id!);
                              },
                            ),
                            SwipeButton(
                              width: 170.w,
                              text: "Skip",
                              height: 45,
                              outline: true,
                              onClick: () {
                                ref
                                    .read(likeProvider.notifier)
                                    .handleLike(action: "Skip");
                              },
                            ),
                          ],
                        ),
                        addVerticalSpacing(AppSpacing.xLarge),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          top: 50,
          right: 20,
          child: GestureDetector(
            onTap: () {
              Get.back();
            },
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.white.withValues(alpha: .3),
              child: IconBuilder(
                iconPath: AppImage.cancelIcon,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SwipedUserCard extends StatelessWidget {
  final String profileImage;
  const SwipedUserCard({
    super.key,
    required this.profileImage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 350,
      width: double.infinity,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          border: Border.all(
            width: 3,
            color: context.secondaryColor,
          )),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: SwipeImageWidget(
          imageUrl: profileImage,
          height: 350,
          usePlaceholder: true,
        ),
      ),
    );
  }
}
