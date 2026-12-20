import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/constants/string_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/account_main/data/get_requests/providers/settings_get_preference_provider.dart';

class BuildEthnicityHeightPickerRow extends HookConsumerWidget {
  const BuildEthnicityHeightPickerRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ValueNotifier<String> minHeight = useState("Select");
    final ValueNotifier<String> maxHeight = useState("Select");

    final controlNotifier = ref.read(textControllersProvider.notifier);
    final minHeightCtrl =
        controlNotifier.getTextController(TextControllerStrings.minHeight);
    final maxHeightCtrl =
        controlNotifier.getTextController(TextControllerStrings.maxHeight);

    useEffect(() {
      Future.microtask(() {
        final pref = ref.read(settingsPreferenceProvider);

        if (minHeightCtrl.text.trim().isEmpty ||
            minHeightCtrl.text == "Select") {
          final minCm =
              (pref.heightRange != null && pref.heightRange!.isNotEmpty)
                  ? pref.heightRange!.first
                  : null;
          final minStr = (minCm != null && minCm > 0)
              ? HelperFunctions.convertCmToHeight(minCm)
              : "Select";
          minHeight.value = minStr;
          minHeightCtrl.text = minStr;
        } else {
          minHeight.value = minHeightCtrl.text;
        }

        if (maxHeightCtrl.text.trim().isEmpty ||
            maxHeightCtrl.text == "Select") {
          final maxCm =
              (pref.heightRange != null && pref.heightRange!.isNotEmpty)
                  ? pref.heightRange!.last
                  : null;
          final maxStr = (maxCm != null && maxCm > 0)
              ? HelperFunctions.convertCmToHeight(maxCm)
              : "Select";
          maxHeight.value = maxStr;
          maxHeightCtrl.text = maxStr;
        } else {
          maxHeight.value = maxHeightCtrl.text;
        }
      });
      return null;
    }, const []);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: CustomLabelDropDown(
            hintText: "Min Height",
            labelText: "Min Height",
            selectedText: minHeight.value,
            isRequired: true,
            items: possibleHumanHeights,
            onChange: (val) {
              final v = val ?? "Select";
              minHeight.value = v;
              minHeightCtrl.text = v;
            },
          ),
        ),
        addHorizontalSpacing(AppSpacing.medium),
        Expanded(
          child: CustomLabelDropDown(
            hintText: "Max Height",
            labelText: "Max Height",
            selectedText: maxHeight.value,
            isRequired: true,
            items: possibleHumanHeights,
            onChange: (val) {
              final v = val ?? "Select";
              maxHeight.value = v;
              maxHeightCtrl.text = v;
            },
          ),
        ),
      ],
    ).paddingSymmetric(vertical: AppSpacing.large);
  }
}

class BuildEthnicitySelector extends ConsumerWidget {
  const BuildEthnicitySelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(profileNotifierProvider);
    return Container(
      width: double.infinity,
      height: context.deviceHeight * .5,
      alignment: Alignment.center,
      padding: EdgeInsets.only(
        top: 14.h,
        bottom: 4.h,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomRadioSelectorBuilder(
              items: ethnicity,
              activeItems: [userState.ethnicity ?? ""],
              onSelected: (selectedValue) {
                ref.read(profileNotifierProvider.notifier).updateProfileState({
                  "ethnicity": selectedValue,
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}

class RelationshipTypeSelector extends ConsumerWidget {
  const RelationshipTypeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(profileNotifierProvider);
    return Container(
      width: double.infinity,
      height: context.deviceHeight * .5,
      alignment: Alignment.center,
      padding: EdgeInsets.only(top: 14.h, bottom: 4.h),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(6.r)),
      child: SingleChildScrollView(
        child: Column(
          children: [
            CustomRadioSelectorBuilder(
              items: ["Open to all", ...familyType],
              activeItems: [...?userState.relationshipTypePreference],
              onSelected: (val) {
                // Persist as a single-selection list
                ref.read(profileNotifierProvider.notifier).updateProfileState({
                  "relationshipTypePreference": [val],
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}

class BuildEthnicityAgePickerRow extends HookConsumerWidget {
  const BuildEthnicityAgePickerRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controlNotifier = ref.read(textControllersProvider.notifier);
    final minAgeCtrl =
        controlNotifier.getTextController(TextControllerStrings.minAge);
    final maxAgeCtrl =
        controlNotifier.getTextController(TextControllerStrings.maxAge);

    useEffect(() {
      Future.microtask(() {
        final state = ref.read(profileViewModelProvider);
        final range = state.preferenceModel?.data?.first.ageRangePreference;

        minAgeCtrl.text = "${(range?.isNotEmpty == true ? range!.first : 18)}";
        maxAgeCtrl.text = "${(range?.isNotEmpty == true ? range!.last : 64)}";
      });
      return null;
    }, const []);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: CustomLabelTextField(
            hintText: "Min Age",
            labelText: "Min Age",
            isNumber: true,
            isRequired: true,
            textCtrl: minAgeCtrl,
            padding: EdgeInsets.only(left: 15.w, right: 2.w),
            suffixIcon:
                SvgPicture.asset(AppImage.dropDown, height: 40.h, width: 40.w),
          ),
        ),
        addHorizontalSpacing(AppSpacing.medium),
        Expanded(
          child: CustomLabelTextField(
            hintText: "Max Age",
            labelText: "Max Age",
            isRequired: true,
            isNumber: true,
            textCtrl: maxAgeCtrl,
            padding: EdgeInsets.only(left: 15.w, right: 2.w),
            suffixIcon:
                SvgPicture.asset(AppImage.dropDown, height: 40.h, width: 40.w),
          ),
        ),
      ],
    ).paddingSymmetric(vertical: AppSpacing.large);
  }
}

class BuildEthnicityDistanceSettings extends HookConsumerWidget {
  final Function(String name, String value) onChange;
  const BuildEthnicityDistanceSettings({super.key, required this.onChange});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pref = ref.watch(settingsPreferenceProvider);
    final initial = (pref.distance ?? 0).toDouble().clamp(1, 1000);
    final ValueNotifier<double> seekValue =
        useState(double.parse(initial.toString()));

    return Container(
      width: double.infinity,
      alignment: Alignment.center,
      margin: EdgeInsets.symmetric(vertical: AppSpacing.large),
      padding: EdgeInsets.only(top: 14.h, bottom: 4.h),
      decoration: BoxDecoration(
        color: context.whiteColor,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CustomText(
            text: "Up to ${(seekValue.value ~/ 1)} KM away",
            fontFamily: "Lato",
          ),
          Slider(
            value: seekValue.value,
            max: 1000,
            min: 1,
            inactiveColor: HexColor("#6D53F4").withValues(alpha: .2),
            activeColor: context.primaryColor,
            onChanged: (value) {
              seekValue.value = value;
              ref
                  .read(textControllersProvider.notifier)
                  .getTextController(TextControllerStrings.maxDistance)
                  .text = value.toStringAsFixed(0);
            },
          ),
          addVerticalSpacing(5),
          CustomText(
            text: "${(seekValue.value ~/ 1)} Km",
            weight: FontWeight.w600,
            isItalic: true,
            fontFamily: "Lato",
          ),
        ],
      ),
    );
  }
}

class BuildLoveLanguagePicker extends HookConsumerWidget {
  const BuildLoveLanguagePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(profileNotifierProvider);
    return Container(
      width: double.infinity,
      alignment: Alignment.center,
      padding: EdgeInsets.only(
        top: 14.h,
        bottom: 4.h,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomRadioSelectorBuilder(
            items: languages,
            activeItems: [...?userState.loveLanguages],
            onSelected: (language) {
              ref.read(profileNotifierProvider.notifier).updateProfileState({
                "loveLanguages": language,
              });
            },
          ),
        ],
      ),
    );
  }
}

class BuildGenderPicker extends HookConsumerWidget {
  const BuildGenderPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(profileNotifierProvider);
    return Container(
      width: double.infinity,
      alignment: Alignment.center,
      padding: EdgeInsets.only(top: 14.h, bottom: 4.h),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(6.r)),
      child: Column(
        children: [
          CustomRadioSelectorBuilder(
            items: [...genderPreference],
            activeItems: [...?userState.genderPreference],
            onSelected: (gender) {
              ref.read(profileNotifierProvider.notifier).updateProfileState({
                "genderPreference": [gender],
              });
            },
          ),
        ],
      ),
    );
  }
}

class BuildReligionPreferencePicker extends ConsumerWidget {
  const BuildReligionPreferencePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(profileNotifierProvider);
    final notifier = ref.read(profileNotifierProvider.notifier);

    final String? selected = (userState.religionPreference?.isNotEmpty ?? false)
        ? userState.religionPreference!.first
        : null;

    return ResponsiveSheetSection(
      maxHeightFactor: 1,
      padding: EdgeInsets.only(top: 10.h, bottom: 4.h),
      child: Center(
        child: CustomRadioSelectorBuilder(
          items: religionPreference,
          // Only one active item
          activeItems: selected != null ? [selected] : const [],
          onSelected: (String value) {
            // Store exactly one choice
            if (value != selected) {
              notifier.updateProfileState({
                "religionPreference": [value],
              });
            }
          },
        ),
      ),
    );
  }
}

class RelationshipIntentionsSelector extends ConsumerWidget {
  const RelationshipIntentionsSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(profileNotifierProvider);

    return ResponsiveSheetSection(
      maxHeightFactor: 0.55,
      padding: EdgeInsets.only(top: 14.h, bottom: 4),
      child: CustomRadioSelectorBuilder(
        items: [...relationshipStatus],
        activeItems: [userState.relationshipStatus ?? ''],
        onSelected: (selectedValue) {
          ref.read(profileNotifierProvider.notifier).updateProfileState({
            "relationshipStatus": selectedValue,
          });
        },
      ),
    );
  }
}

class ActivityLevelSelector extends ConsumerWidget {
  const ActivityLevelSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(profileNotifierProvider);

    return Container(
      width: 1.sw,
      height: context.deviceHeight * .4,
      padding: EdgeInsets.only(top: 14.h, bottom: 4),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomRadioSelectorBuilder(
              items: [...activityLevels],
              activeItems: [userState.activityLevel ?? ''],
              onSelected: (selectedValue) {
                ref.read(profileNotifierProvider.notifier).updateProfileState({
                  "activityLevel": selectedValue,
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}

class DrinkingPreferenceSelector extends ConsumerWidget {
  const DrinkingPreferenceSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(profileNotifierProvider);

    return ResponsiveSheetSection(
      maxHeightFactor: 0.45,
      padding: EdgeInsets.only(top: 14.h, bottom: 4),
      child: CustomRadioSelectorBuilder(
        items: [...alcohols],
        activeItems: [userState.alcohol ?? ""],
        onSelected: (selectedValue) {
          ref.read(profileNotifierProvider.notifier).updateProfileState({
            "alcohol": selectedValue,
          });
        },
      ),
    );
  }
}

class SmokingPreferenceSelector extends ConsumerWidget {
  const SmokingPreferenceSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(profileNotifierProvider);

    return ResponsiveSheetSection(
      maxHeightFactor: 0.65,
      padding: EdgeInsets.only(top: 14.h, bottom: 4),
      child: CustomRadioSelectorBuilder(
        items: [...smokingOptions],
        activeItems: [userState.smoke ?? ""],
        onSelected: (selectedValue) {
          ref.read(profileNotifierProvider.notifier).updateProfileState({
            "smoke": selectedValue,
          });
        },
      ),
    );
  }
}

class PoliticalViewSelector extends ConsumerWidget {
  const PoliticalViewSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(profileNotifierProvider);

    return Container(
      width: double.infinity,
      height: context.deviceHeight * .6,
      padding: EdgeInsets.only(top: 14.h, bottom: 4),
      child: SingleChildScrollView(
        child: Column(
          children: [
            CustomRadioSelectorBuilder(
              items: [...politicalView],
              activeItems: [userState.politicalView ?? ""],
              onSelected: (selectedValue) {
                ref.read(profileNotifierProvider.notifier).updateProfileState({
                  "politicalView": selectedValue, // was "political_view"
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}

class ImportantValuesSelector extends ConsumerWidget {
  const ImportantValuesSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileNotifierProvider);

    return MultiSelectOptionList(
      title: "Important values",
      items: [...importantValues],
      activeItems: profile.importantValues ?? [],
      onSelected: (selected) {
        ref.read(profileNotifierProvider.notifier).updateProfileState({
          "importantValues": selected,
        });
      },
    );
  }
}

class DealbreakersSelector extends ConsumerWidget {
  const DealbreakersSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileNotifierProvider);
    final notifier = ref.read(profileNotifierProvider.notifier);
    final currentDealBreakers = List<String>.from(profile.dealBreakers ?? []);

    return MultiSelectOptionList(
      title: "Dealbreakers",
      items: dealbreakers,
      activeItems: currentDealBreakers,
      onSelected: (selected) {
        final updatedList = List<String>.from(currentDealBreakers);

        if (updatedList.contains(selected)) {
          updatedList.remove(selected);
        } else {
          updatedList.add(selected);
        }

        notifier.updateProfileState({
          "dealBreakers": updatedList,
        });
      },
    );
  }
}

class HobbiesAndInterestsSelector extends ConsumerWidget {
  const HobbiesAndInterestsSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileNotifierProvider);
    final selected = profile.interests ?? [];

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.all(16),
        children: interests.entries.map((section) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text: section.key,
                size: 14.sp,
                weight: FontWeight.w600,
              ),
              addVerticalSpacing(8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: section.value.map((hobby) {
                  final isSelected = selected.contains(hobby);
                  return SelectableChip(
                    label: hobby,
                    isSelected: isSelected,
                    onTap: () {
                      final updated = List<String>.from(selected);
                      isSelected ? updated.remove(hobby) : updated.add(hobby);
                      ref
                          .read(profileNotifierProvider.notifier)
                          .updateProfileState({
                        "interests": updated,
                      });
                    },
                  );
                }).toList(),
              ),
              addVerticalSpacing(16),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class CommunicationStyleSelector extends ConsumerWidget {
  const CommunicationStyleSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileNotifierProvider);

    return MultiSelectOptionList(
      title: "Communication Style",
      items: [...communicationStyle],
      activeItems: profile.communicationStyle ?? [],
      onSelected: (newSelection) {
        ref.read(profileNotifierProvider.notifier).updateProfileState({
          "communicationStyle": newSelection,
        });
      },
    );
  }
}

class ResponsiveSheetSection extends StatelessWidget {
  final Widget child;
  final double maxHeightFactor;
  final EdgeInsetsGeometry? padding;

  const ResponsiveSheetSection({
    super.key,
    required this.child,
    this.maxHeightFactor = 0.75,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final maxH = (h * maxHeightFactor).clamp(280.0, double.infinity);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxH),
      child: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: child,
        ),
      ),
    );
  }
}
