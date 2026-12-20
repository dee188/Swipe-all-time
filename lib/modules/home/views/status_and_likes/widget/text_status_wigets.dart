import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_editor_plus/data/data.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/home/views/status_and_likes/data/status_provider.dart';

class TextStatusActionButtonRow extends ConsumerWidget {
  final Function(String) onEmojiPicked;
  const TextStatusActionButtonRow({
    super.key,
    required this.onEmojiPicked,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () {
            Get.back();
          },
          child: CircleAvatar(
            radius: 20.r,
            backgroundColor: HexColor("#DADADA"),
            child: Icon(
              Icons.close,
              size: 15.sp,
              color: Colors.black,
            ),
          ),
        ),
        Row(
          children: [
            EmojiHandler(onEmojiPicked: onEmojiPicked),
            addHorizontalSpacing(10),
            GestureDetector(
              onTap: () {
                ref.read(statusProvider.notifier).changeBackgroundColor();
              },
              child: CircleAvatar(
                radius: 20.r,
                backgroundColor: HexColor("#DADADA"),
                child: Icon(
                  Icons.color_lens_outlined,
                  size: 20.sp,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class EmojiHandler extends StatelessWidget {
  const EmojiHandler({
    super.key,
    required this.onEmojiPicked,
  });

  final Function(String p1) onEmojiPicked;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton(
      position: PopupMenuPosition.under,
      padding: EdgeInsets.zero,
      elevation: 0,
      splashRadius: 0,
      color: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      constraints: BoxConstraints(
        maxWidth: context.deviceWidth,
      ),
      itemBuilder: (cxt) {
        return [
          PopupMenuItem(
            enabled: false,
            labelTextStyle: WidgetStateProperty.all(TextStyle()),
            child: Container(
              height: 50.h,
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.transparent,
                // color: HexColor("#DADADA"),
              ),
              width: context.deviceWidth,
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.medium,
                ),
                scrollDirection: Axis.horizontal,
                itemBuilder: (cxt, index) {
                  String emoji = emojis[index];
                  return GestureDetector(
                    onTap: () {
                      onEmojiPicked(emoji);
                      Get.back();
                    },
                    child: Center(
                      child: Text(
                        emoji,
                        style: TextStyle(fontSize: 30.sp),
                      ),
                    ),
                  );
                },
                separatorBuilder: (_, __) {
                  return addHorizontalSpacing(AppSpacing.small);
                },
                itemCount: emojis.length,
              ),
            ),
          ),
        ];
      },
      child: CircleAvatar(
        radius: 20.r,
        backgroundColor: HexColor("#DADADA"),
        child: Icon(
          Icons.emoji_emotions_outlined,
          size: 20.sp,
          color: Colors.black,
        ),
      ),
    );
  }
}
