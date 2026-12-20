import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/models/profile_details_model.dart';
import 'package:swipe/modules/profile/model/basic_info_model.dart';

class BlurEffectBox extends StatelessWidget {
  const BlurEffectBox({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        child: ClipRRect(
          child: SizedBox(
            height: context.deviceHeight * 0.20,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 1, sigmaY: 2),
              child: Container(
                color: HexColor("#32174C").withValues(alpha: 0.1),
              ),
            ),
          ),
        ));
  }
}

class TopNavRow extends StatelessWidget {
  final bool isMatched;
  const TopNavRow({
    super.key,
    required this.isMatched,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: context.isSmallDevice ? 45 : 60,
      left: Constants.pageHorizontalPadding,
      right: Constants.pageHorizontalPadding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              Get.back();
            },
            child: Container(
              height: 40.sp,
              width: 40.sp,
              decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: Colors.white,
                    width: 1,
                  )),
              child: Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
                size: 16.sp,
              ),
            ),
          ),
          if (isMatched)
            GestureDetector(
              onTap: () {
                Get.back();
              },
              child: Container(
                height: 40.sp,
                width: 40.sp,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: Colors.white,
                    width: .1.w,
                  ),
                ),
                child: Icon(
                  Icons.chat_bubble_outlined,
                  color: Colors.white,
                  size: 20.sp,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class UserNameInfoBox extends StatelessWidget {
  final BasicInfoData? basicInfo;
  final ProfileDetailsInfo profileInfo;
  final bool isMe;
  const UserNameInfoBox({
    super.key,
    required this.profileInfo,
    required this.isMe,
    this.basicInfo,
  });

  int _calculateAge(DateTime dob) {
    final now = DateTime.now();
    int age = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age;
  }

  @override
  Widget build(BuildContext context) {
    final name = profileInfo.fullName ?? basicInfo?.name ?? "";
    final dob = basicInfo?.dateOfBirth;
    final age = dob != null ? _calculateAge(dob) : null;

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.bottomLeft,
            colors: [
              Colors.transparent,
              HexColor("#32174C").withValues(alpha: 0.12),
              HexColor("#32174C").withValues(alpha: 0.75),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ✅ Name + Age like "Cole (28)"
            if (name.isNotEmpty)
              SizedBox(
                width: context.deviceWidth * 0.9,
                child: Center(
                  child: CustomText(
                    maxLines: 1,
                    text: age != null ? "$name ($age)" : name,
                    size: context.isSmallDevice ? 26 : 30,
                    overflow: TextOverflow.ellipsis,
                    fontFamily: "Lato",
                    weight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            addVerticalSpacing(AppSpacing.xSmall),
            // ✅ Location below in smaller uppercase
            if (profileInfo.location != null)
              SizedBox(
                width: 256.w,
                child: Center(
                  child: CustomText(
                    maxLines: 2,
                    text:
                        "${profileInfo.location?.city ?? ''}, ${profileInfo.location?.country ?? ''}"
                            .toUpperCase(),
                    size: context.isSmallDevice ? 10 : 11,
                    fontFamily: "Lato",
                    letterSpacing: 2,
                    isCenter: true,
                    color: Colors.white,
                    weight: FontWeight.w500,
                  ),
                ),
              ),
            addVerticalSpacing(context.isSmallDevice ? 0 : AppSpacing.medium),
          ],
        ),
      ),
    );
  }
}
