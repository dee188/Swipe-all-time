import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/modern_calender.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/data/state/auth_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/date_picker.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';

class DOBSelectionView extends HookConsumerWidget {
  const DOBSelectionView({super.key});

  Widget _zodiacCard(
      dynamic selectedDate, BuildContext context, WidgetRef ref) {
    if (selectedDate == null) return const SizedBox.shrink();
    final name = _getZodiacName(selectedDate);
    final info = _signs[name]!;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 24.h),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      decoration: BoxDecoration(
        color: const Color(0xFFE7D9F5),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        children: [
          CustomText(
            text: "You are Zodiac Sign is :",
            size: 14.sp,
            weight: FontWeight.w400,
            color: context.primaryColor,
          ),
          addVerticalSpacing(8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomText(
                text: name,
                size: 20.sp,
                weight: FontWeight.w700,
                color: context.blackColor,
              ),
              addHorizontalSpacing(6),
              CustomText(
                text: info.glyph,
                size: 18.sp,
                weight: FontWeight.w400,
                color: context.primaryColor,
              ),
            ],
          ),
          addVerticalSpacing(8),
          SizedBox(
            width: 260.w,
            child: CustomText(
              text: "is a ${info.element} sign known for being ${info.blurb}",
              size: 12.sp,
              letterHeight: 1.4,
              isCenter: true,
              weight: FontWeight.w400,
              color: context.primaryColor,
            ),
          ),
          addVerticalSpacing(24),
          GestureDetector(
            onTap: () {
              ref.read(profileNotifierProvider.notifier).showZodiacBestMatch();
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 44.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: context.secondaryColor2,
                borderRadius: BorderRadius.circular(30.r),
              ),
              child: CustomText(
                text: "See best matches",
                size: 12.sp,
                weight: FontWeight.w600,
                color: context.primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dobCtrl = useTextEditingController();
    final canProceed = useState(false);

    // Register the controller with TextControllersNotifier *after* build
    useEffect(() {
      Future.microtask(() {
        ref
            .read(textControllersProvider.notifier)
            .getTextController(TextControllerStrings.dob);
      });
      return () => dobCtrl.dispose();
    }, const []);

    // keep "Continue" enabled/disabled automatically
    useEffect(() {
      void listener() => canProceed.value = dobCtrl.text.trim().isNotEmpty;
      dobCtrl.addListener(listener);
      return () => dobCtrl.removeListener(listener);
    }, [dobCtrl]);

    /* ──────────────────────────────
     *  DATE-PICKER STATE
     * ────────────────────────────*/
    final dateInfo = ref.watch(datePickerProvider);
    final dateNotifier = ref.read(datePickerProvider.notifier);
    final profileNotifier = ref.read(profileNotifierProvider.notifier);
    final selectedDate = dateInfo.selectedDate;

    ref.listen<AuthViewState>(authViewModelProvider, (prev, next) {
      // Only react when dob process finishes
      if (prev?.isUpdatingDOB == true && next.isUpdatingDOB == false) {
        if (next.responseModel != null) {
          Get.toNamed(Routes.essentialSelectionScreen);
        } else if (next.errorMessage != null) {
          ToastNotification.showCustomNotification(
            context,
            isSuccess: false,
            subTitle: next.errorMessage!,
            title: 'Error!',
          );

          // Clear the error message so it doesn’t repeat
          ref.read(authViewModelProvider.notifier).clearErrorMessage();
        }
      }
    });

    Future<void> pickDate() async {
      final picked = await showModalBottomSheet<DateTime>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.black.withValues(alpha: .4),
        builder: (_) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 12),
          child: Center(
            child: ModernCalendar(
              initialDate: selectedDate, // ← NEW
              onDatePicked: (d) => Navigator.pop(context, d),
            ),
          ),
        ),
      );

      // if (picked != null) {
      //   dateNotifier.setDate(picked);
      //   dobCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
      // }
      if (picked != null) {
        final age = DateTime.now().year - picked.year;

        if (age < 18) {
          if (context.mounted) {
            ToastNotification.showCustomNotification(
              context,
              isSuccess: false,
              title: "Age Restriction",
              subTitle: "You must be at least 18 years old to use this app.",
            );
            return;
          }
        }

        dateNotifier.setDate(picked);
        dobCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
      }
    }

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
                  text: "What’s your date of birth?",
                  fontFamily: "Lato",
                  letterHeight: 1.1,
                  weight: FontWeight.w700,
                  letterSpacing: -1,
                  size: HelperFunctions.isTabletDevice(context)
                      ? 22
                      : HelperFunctions.getItemSize(
                          38,
                          13,
                        ),
                ),
                addVerticalSpacing(10),
                SizedBox(
                  width: 330.w,
                  child: CustomText(
                    text: "Only potential matches can see your age",
                    fontFamily: "Lato",
                    letterHeight: 1.3,
                    size:
                        HelperFunctions.isTabletDevice(context) ? 14.sp : 12.sp,
                    color: context.textGreyColor,
                  ),
                ),
                addVerticalSpacing(20),
                CustomLabelTextField(
                  hintText: "Date of birth",
                  textCtrl: dobCtrl,
                  isReadOnly: true,
                  onChange: (val) {
                    canProceed.value = val?.trim().isNotEmpty ?? false;
                  },
                  padding: EdgeInsets.only(
                    left: 15.w,
                    right: 2.w,
                    top: 0.h,
                    bottom: 0.h,
                  ),
                  suffixIcon: GestureDetector(
                    onTap: pickDate,
                    child: SvgPicture.asset(
                      AppImage.pickedDate,
                      height: 40.h,
                      width: 40.w,
                    ),
                  ),
                ),
              ],
            ),
            Spacer(),
            _zodiacCard(selectedDate, context, ref),
            addVerticalSpacing(50),
            SwipeButton(
              width: 200,
              text: "Continue",
              textColor: context.buttonTextColor,
              textFontWeight: FontWeight.w600,
              onClick: canProceed.value
                  ? () {
                      profileNotifier.storeDob();
                    }
                  : null,
            ),
            addVerticalSpacing(40),
          ],
        ),
      ),
    );
  }
}

class _SignInfo {
  final String glyph; // 🐏 etc.
  final String element; // Fire / Earth / …
  final String blurb;
  const _SignInfo(this.glyph, this.element, this.blurb);
}

const Map<String, _SignInfo> _signs = {
  'Aries': _SignInfo(
    '♈︎',
    'Fire',
    'bold, energetic, assertive, and passionate.',
  ),
  'Taurus': _SignInfo(
    '♉︎',
    'Earth',
    'grounded, reliable, and sensual.',
  ),
  'Gemini': _SignInfo(
    '♊︎',
    'Air',
    'curious, social, and quick-witted.',
  ),
  'Cancer': _SignInfo(
    '♋︎',
    'Water',
    'intuitive, nurturing, and protective.',
  ),
  'Leo': _SignInfo(
    '♌︎',
    'Fire',
    'charismatic, confident, and creative.',
  ),
  'Virgo': _SignInfo(
    '♍︎',
    'Earth',
    'analytical, practical, and meticulous.',
  ),
  'Libra': _SignInfo(
    '♎︎',
    'Air',
    'diplomatic, charming, and fair-minded.',
  ),
  'Scorpio': _SignInfo(
    '♏︎',
    'Water',
    'intense, resourceful, and passionate.',
  ),
  'Sagittarius': _SignInfo(
    '♐︎',
    'Fire',
    'adventurous, optimistic, and freedom-loving.',
  ),
  'Capricorn': _SignInfo(
    '♑︎',
    'Earth',
    'ambitious, disciplined, and persistent.',
  ),
  'Aquarius': _SignInfo(
    '♒︎',
    'Air',
    'innovative, independent, and humanitarian.',
  ),
  'Pisces': _SignInfo(
    '♓︎',
    'Water',
    'empathetic, artistic, and dreamy.',
  ),
};

String _getZodiacName(DateTime d) {
  final m = d.month, day = d.day;
  if ((m == 3 && day >= 21) || (m == 4 && day <= 19)) {
    return 'Aries';
  } else if ((m == 4 && day >= 20) || (m == 5 && day <= 20)) {
    return 'Taurus';
  } else if ((m == 5 && day >= 21) || (m == 6 && day <= 20)) {
    return 'Gemini';
  } else if ((m == 6 && day >= 21) || (m == 7 && day <= 22)) {
    return 'Cancer';
  } else if ((m == 7 && day >= 23) || (m == 8 && day <= 22)) {
    return 'Leo';
  } else if ((m == 8 && day >= 23) || (m == 9 && day <= 22)) {
    return 'Virgo';
  } else if ((m == 9 && day >= 23) || (m == 10 && day <= 22)) {
    return 'Libra';
  } else if ((m == 10 && day >= 23) || (m == 11 && day <= 21)) {
    return 'Scorpio';
  } else if ((m == 11 && day >= 22) || (m == 12 && day <= 21)) {
    return 'Sagittarius';
  } else if ((m == 12 && day >= 22) || (m == 1 && day <= 19)) {
    return 'Capricorn';
  } else if ((m == 1 && day >= 20) || (m == 2 && day <= 18)) {
    return 'Aquarius';
  } else {
    return 'Pisces'; // Feb-19 – Mar-20
  }
}
