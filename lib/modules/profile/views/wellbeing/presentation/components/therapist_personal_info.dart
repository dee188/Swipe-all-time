import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/view_model/welbeing_notifier.dart';

class TherapistPersonalProfileStep extends StatefulHookConsumerWidget {
  const TherapistPersonalProfileStep({super.key});

  @override
  ConsumerState<TherapistPersonalProfileStep> createState() =>
      _TherapistPersonalProfileStepState();
}

class _TherapistPersonalProfileStepState
    extends ConsumerState<TherapistPersonalProfileStep> {
  final genders = const [
    'Male',
    'Female',
    'Non-binary',
    'Prefer not to say',
  ];
  final Map<String, List<String>> statesByCountry = {
    "United States": [
      "Alabama",
      "Alaska",
      "Arizona",
      "Arkansas",
      "California",
      "Colorado",
      "Connecticut",
      "Delaware",
      "Florida",
      "Georgia",
      "Hawaii",
      "Idaho",
      "Illinois",
      "Indiana",
      "Iowa",
      "Kansas",
      "Kentucky",
      "Louisiana",
      "Maine",
      "Maryland",
      "Massachusetts",
      "Michigan",
      "Minnesota",
      "Mississippi",
      "Missouri",
      "Montana",
      "Nebraska",
      "Nevada",
      "New Hampshire",
      "New Jersey",
      "New Mexico",
      "New York",
      "North Carolina",
      "North Dakota",
      "Ohio",
      "Oklahoma",
      "Oregon",
      "Pennsylvania",
      "Rhode Island",
      "South Carolina",
      "South Dakota",
      "Tennessee",
      "Texas",
      "Utah",
      "Vermont",
      "Virginia",
      "Washington",
      "West Virginia",
      "Wisconsin",
      "Wyoming",
    ],
    "United Kingdom": [
      "England",
      "Scotland",
      "Wales",
      "Northern Ireland",
    ],
    "Canada": [
      "Alberta",
      "British Columbia",
      "Manitoba",
      "New Brunswick",
      "Newfoundland and Labrador",
      "Northwest Territories",
      "Nova Scotia",
      "Nunavut",
      "Ontario",
      "Prince Edward Island",
      "Quebec",
      "Saskatchewan",
      "Yukon",
    ],
  };
  late final List<String> countries;

  @override
  void initState() {
    super.initState();
    countries = statesByCountry.keys.toList();
  }

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(personalProfileProvider);
    final vm = ref.read(personalProfileProvider.notifier);

    // Controllers
    final fullNameCtrl = useTextEditingController(text: st.fullName ?? '');
    final addressCtrl = useTextEditingController(text: st.address ?? '');

    // keep state in sync with controllers
    useEffect(() {
      void syncName() => vm.update({
            'fullName': fullNameCtrl.text.trim().isEmpty
                ? null
                : fullNameCtrl.text.trim()
          });
      void syncAddr() => vm.update({
            'address':
                addressCtrl.text.trim().isEmpty ? null : addressCtrl.text.trim()
          });
      fullNameCtrl.addListener(syncName);
      addressCtrl.addListener(syncAddr);
      return () {
        fullNameCtrl.removeListener(syncName);
        addressCtrl.removeListener(syncAddr);
      };
    }, [fullNameCtrl, addressCtrl]);

    // derived lists
    final country = st.country;
    final states = country == null
        ? const <String>[]
        : (statesByCountry[country] ?? const []);

    // validators
    bool isValid() {
      return [
        st.fullName?.isNotEmpty ?? false,
        st.dob != null,
        st.gender?.isNotEmpty ?? false,
        st.address?.isNotEmpty ?? false,
        st.country?.isNotEmpty ?? false,
        st.state?.isNotEmpty ?? false,
      ].every((e) => e == true);
    }

    String? firstMissingField() {
      if (st.fullName?.isNotEmpty != true) return "Full name is required.";
      if (st.dob == null) return "Date of birth is required.";
      if (st.gender?.isNotEmpty != true) return "Please select your gender.";
      if (st.address?.isNotEmpty != true) {
        return "Residential address is required.";
      }
      if (st.country?.isNotEmpty != true) return "Please select country.";
      if (st.state?.isNotEmpty != true) return "Please select state.";

      return null;
    }

    Future<void> pickDob() async {
      final now = DateTime.now();
      final firstDate = DateTime(1900);
      final lastDate = now;
      final initial = st.dob ?? DateTime(now.year - 18, now.month, now.day);
      final picked = await showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: firstDate,
        lastDate: lastDate,
        initialEntryMode: DatePickerEntryMode.calendarOnly,
        builder: (ctx, child) {
          // match app theme if needed
          return Theme(
            data: Theme.of(ctx),
            child: child!,
          );
        },
      );
      if (picked != null) vm.update({'dob': picked});
    }

    String dobLabel(DateTime? d) {
      if (d == null) return "MM-DD-YYYY";
      final mm = d.month.toString().padLeft(2, '0');
      final dd = d.day.toString().padLeft(2, '0');
      final yy = d.year.toString();
      return "$mm-$dd-$yy";
    }

    return Scaffold(
      backgroundColor: context.backgroundColor,
      resizeToAvoidBottomInset: true,
      bottomNavigationBar: Container(
        color: context.backgroundColor,
        padding: EdgeInsets.fromLTRB(
          Constants.pageHorizontalPadding,
          10.h,
          Constants.pageHorizontalPadding,
          20.h,
        ),
        child: SwipeButton(
          text: "Continue",
          width: 1.sw,
          onClick: isValid() && !st.submitting
              ? () {
                  Get.toNamed(Routes.therapistProfessionSetup);
                }
              : () {
                  final msg = firstMissingField() ??
                      "Please complete all required fields.";
                  ToastNotification.showSimpleNotification(title: msg);
                },
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
          vertical: 40.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            addVerticalSpacing(AppSpacing.xLarge),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Get.back(),
                  child: SizedBox(
                    height: 40.h,
                    width: 40.w,
                    child: Center(
                      child: SvgPicture.asset(
                        AppImage.mainBackIcon,
                      ),
                    ),
                  ),
                ),
                CustomText(
                  text: "1 of 4",
                  size: 16.sp,
                  color: context.ashColor,
                  weight: FontWeight.w700,
                ),
              ],
            ),
            addVerticalSpacing(AppSpacing.medium),
            CustomText(
              text: "Personal profile",
              size: HelperFunctions.isTabletDevice(context) ? 34.sp : 30.sp,
              weight: FontWeight.w700,
              color: context.blackColor,
              fontFamily: "Lato",
            ),
            CustomText(
              text: 'Please note that this information will be verified.',
              size: HelperFunctions.isTabletDevice(context) ? 12.sp : 14.sp,
              weight: FontWeight.w400,
              color: context.ashColor,
              fontFamily: "Lato",
            ),
            addVerticalSpacing(AppSpacing.medium),

            // Full Name *
            CustomLabelTextField(
              labelText: "Full Name",
              isRequired: true,
              hintText: "Enter full name",
              radius: 30.r,
              boxHPadding: 8,
              textCtrl: fullNameCtrl,
              textInputForm: [
                LengthLimitingTextInputFormatter(60),
              ],
            ),
            addVerticalSpacing(AppSpacing.medium),

            CustomLabelTextField(
              labelText: "Date of Birth",
              hintText: dobLabel(st.dob),
              radius: 30.r,
              boxHPadding: 8,
              isReadOnly: true,
              padding: EdgeInsets.only(
                left: 15.w,
                right: 5.w,
                top: 0.h,
                bottom: 0.h,
              ),
              suffixIcon: GestureDetector(
                onTap: pickDob,
                child: SvgPicture.asset(
                  AppImage.pickedDate,
                  height: 40.h,
                  width: 40.w,
                ),
              ),
            ),
            addVerticalSpacing(AppSpacing.medium),

            // Gender (dropdown)
            CustomLabelDropDown(
              labelText: "Gender",
              hintText: "Select gender",
              items: genders,
              selectedText: st.gender,
              radius: 30.r,
              onChange: (val) => vm.update({'gender': val}),
            ),
            addVerticalSpacing(AppSpacing.medium),

            // Residential Address *
            CustomLabelTextField(
              labelText: "Residential Address",
              isRequired: true,
              hintText: "Enter address",
              radius: 30.r,
              boxHPadding: 8,
              textCtrl: addressCtrl,
              textInputForm: [
                LengthLimitingTextInputFormatter(120),
              ],
            ),
            addVerticalSpacing(AppSpacing.medium),

            // Country of Practice (dropdown)
            CustomLabelDropDown(
              labelText: "Country of Practice",
              hintText: "Select country",
              items: countries,
              selectedText: st.country,
              radius: 30.r,
              onChange: (val) {
                vm.update({'country': val, 'state': null});
              },
            ),
            addVerticalSpacing(AppSpacing.medium),

            // State of Practice (dropdown) depends on country
            CustomLabelDropDown(
              labelText: "State of Practice",
              hintText: "Select state",
              items: states.cast<String>(),
              selectedText: st.state,
              radius: 30.r,
              onChange: (val) => vm.update({'state': val}),
            ),

            addVerticalSpacing(AppSpacing.large),
          ],
        ),
      ),
    );
  }
}
