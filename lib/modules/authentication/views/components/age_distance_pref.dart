import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/local_data_exporter.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';

class AgeDistancePreferenceView extends StatefulHookConsumerWidget {
  const AgeDistancePreferenceView({super.key});

  @override
  ConsumerState<AgeDistancePreferenceView> createState() =>
      _AgeDistancePreferenceViewState();
}

class _AgeDistancePreferenceViewState
    extends ConsumerState<AgeDistancePreferenceView> {
  int? _minPreferredAge;
  int? _maxPreferredAge;
  double? _preferredDistance;

  @override
  void initState() {
    super.initState();
    final user = ref.read(profileNotifierProvider);
    _minPreferredAge = user.minPreferredAge;
    _maxPreferredAge = user.maxPreferredAge;
  }

  bool get _canProceed {
    final user = ref.watch(profileNotifierProvider);

    final minAge = _minPreferredAge ?? user.minPreferredAge;
    final maxAge = _maxPreferredAge ?? user.maxPreferredAge;
    final distance = _preferredDistance ?? user.preferredDistance;

    return minAge != null &&
        maxAge != null &&
        minAge < maxAge &&
        distance != null;
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(profileNotifierProvider);
    final profNotifier = ref.read(profileNotifierProvider.notifier);
    final state = ref.watch(authViewModelProvider);
    final notifier = ref.read(authViewModelProvider.notifier);

    final canProceed = _canProceed;

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () {
            Get.back();
          },
          child: SizedBox(
            height: 24.h,
            width: 24.w,
            child: Center(
              child: SvgPicture.asset(
                AppImage.backIcon,
                colorFilter: ColorFilter.mode(
                  context.primaryColor,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
        actions: [
          CustomText(
            text: '6 / 7',
            fontFamily: "Lato",
            letterHeight: 1.1,
            weight: FontWeight.w500,
            letterSpacing: -1,
            size: 20.sp,
            color: context.textGreyColor,
          ).paddingOnly(
            right: Constants.pageHorizontalPadding,
          ),
        ],
      ),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                addVerticalSpacing(10),
                CustomText(
                  text: "What’s your preferred\nage range and\ndistance",
                  fontFamily: "Lato",
                  letterHeight: 1.1,
                  weight: FontWeight.w700,
                  letterSpacing: -1,
                  size: HelperFunctions.isTabletDevice(context)
                      ? 22.sp
                      : HelperFunctions.getItemSize(38, 13),
                ),
                addVerticalSpacing(40),

                /// Age Selection
                CustomText(
                  text: "Preferred age",
                  size: 14,
                  weight: FontWeight.w600,
                ),
                addVerticalSpacing(12),
                Row(
                  children: [
                    Expanded(
                      child: CustomLabelDropDown(
                        labelText: "Min age",
                        hintText: "18",
                        selectedText:
                            (_minPreferredAge ?? userState.minPreferredAge)
                                ?.toString(),
                        onChange: (value) {
                          final parsed = int.tryParse(value!);
                          if (parsed != null) {
                            setState(() {
                              _minPreferredAge = parsed;
                            });
                            profNotifier.updateProfileState({
                              "minPreferredAge": parsed,
                            });
                          }
                        },
                        items: List.generate(
                          63,
                          (index) => (18 + index).toString(),
                        ),
                      ),
                    ),
                    20.horizontalSpace,
                    Expanded(
                      child: CustomLabelDropDown(
                        labelText: "Max age",
                        hintText: "80",
                        selectedText:
                            (_maxPreferredAge ?? userState.maxPreferredAge)
                                ?.toString(),
                        onChange: (value) {
                          final parsed = int.tryParse(value!);
                          if (parsed != null) {
                            setState(() {
                              _maxPreferredAge = parsed;
                            });
                            profNotifier.updateProfileState({
                              "maxPreferredAge": parsed,
                            });
                          }
                        },
                        items: List.generate(
                            63, (index) => (18 + index).toString()),
                      ),
                    ),
                  ],
                ),
                addVerticalSpacing(24),

                /// Distance Slider
                CustomText(
                  text: "Distance/Location Preference",
                  size: 14,
                  weight: FontWeight.w600,
                ),
                addVerticalSpacing(12),
                Container(
                  padding: EdgeInsets.symmetric(
                    vertical: 10.h,
                    horizontal: 16.w,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    color: context.isDarkMode
                        ? context.fieldColor.withValues(alpha: .6)
                        : context.whiteColor,
                  ),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.center,
                        child: CustomText(
                          text:
                              "Up to ${_preferredDistance?.roundToDouble() ?? 100} KM away",
                          size: 14.sp,
                        ),
                      ),
                      SizedBox(
                        width: 1.sw,
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: context.primaryColor,
                            inactiveTrackColor:
                                context.primaryColor.withValues(alpha: .3),
                            thumbColor: context.primaryColor,
                            overlayColor:
                                context.primaryColor.withValues(alpha: .2),
                            trackHeight: 2.h,
                            thumbShape:
                                RoundSliderThumbShape(enabledThumbRadius: 6.r),
                          ),
                          child: Slider(
                            value: _preferredDistance ??
                                (userState.preferredDistance ?? 100).toDouble(),
                            min: 10,
                            max: 1000,
                            divisions: 99,
                            label:
                                "${_preferredDistance?.toInt() ?? userState.preferredDistance ?? 100} KM",
                            onChanged: (value) {
                              setState(() {
                                _preferredDistance = value;
                              });
                              profNotifier.updateProfileState({
                                "preferredDistance": value.toInt(),
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                addVerticalSpacing(10),
              ],
            ),

            /// Continue Button
            Column(
              children: [
                SwipeButton(
                  width: 200,
                  text: "Continue",
                  loading: state.isUpdatingAgeRangeDistance,
                  textColor: context.buttonTextColor,
                  textFontWeight: FontWeight.w600,
                  onClick: canProceed
                      ? () {
                          final minAge =
                              _minPreferredAge ?? userState.minPreferredAge;
                          final maxAge =
                              _maxPreferredAge ?? userState.maxPreferredAge;
                          final distance =
                              _preferredDistance ?? userState.preferredDistance;

                          // Prevent null values (optional safety net)
                          if (minAge == null ||
                              maxAge == null ||
                              distance == null) {
                            HelperFunctions.showNewCustomDialog(
                              context,
                              message: "Please complete all fields.",
                            );
                            return;
                          }

                          _updateAgeRangeDistance(
                            context,
                            notifier: notifier,
                            maxDistance: distance.toInt(),
                            ageRange: [minAge, maxAge],
                            minAge: minAge,
                            maxAge: maxAge,
                          );
                          LocalDataHandler.storeData(
                            itemKey: LocalDataString.lastOnboardingPath,
                            data: Routes.profileKnowMoreScreen,
                          );
                        }
                      : null,
                ),
                addVerticalSpacing(40),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _updateAgeRangeDistance(
    BuildContext context, {
    required AuthViewModel notifier,
    required int maxDistance,
    required List<int> ageRange,
    required int minAge,
    required int maxAge,
  }) async {
    await notifier.updateAgeRangeDistance(
      context,
      maxDistance: maxDistance,
      ageRange: ageRange,
      minAge: minAge,
      maxAge: maxAge,
    );
  }
}
