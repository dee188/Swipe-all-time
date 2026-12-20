import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/constants/string_constants.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/account_main/data/get_requests/providers/settings_get_preference_provider.dart';
import 'package:swipe/modules/profile/views/widgets/preference_bottom_sheet_box.dart';

class InterestSelectorBuilder extends StatelessWidget {
  final Map<String, List<String>> items;
  final List<String> selectedSubItems;
  final Function(String) onSelect;
  const InterestSelectorBuilder({
    super.key,
    required this.items,
    required this.selectedSubItems,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = selectedSubItems.length == 7;

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 20),
      itemBuilder: (context, index) {
        String label = items.keys.elementAt(index);
        return InterestWrapSection(
          sectionList: items[label] ?? [],
          label: label,
          onSelect: onSelect,
          selectedList: selectedSubItems,
          isCompleted: isCompleted,
        );
      },
      separatorBuilder: (_, __) => addVerticalSpacing(20),
      itemCount: items.keys.length,
    );
  }
}

class InterestWrapSection extends StatelessWidget {
  final List<String> sectionList, selectedList;
  final String label;
  final Function(String) onSelect;
  final bool isCompleted;

  const InterestWrapSection({
    super.key,
    required this.sectionList,
    required this.selectedList,
    required this.label,
    required this.onSelect,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: label,
          size: 16,
          weight: FontWeight.w700,
          fontFamily: "Lato",
        ),
        addVerticalSpacing(15),
        Wrap(
          runSpacing: 10,
          spacing: 10,
          children: sectionList.map((item) {
            return InterestItemBox(
              label: item,
              isSelected: selectedList.contains(item),
              onSelect: onSelect,
              isCompleted: isCompleted,
            );
          }).toList(),
        ),
      ],
    );
  }
}

class InterestItemBox extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Function(String) onSelect;
  final bool isCompleted;

  const InterestItemBox({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onSelect,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () {
            if (!isCompleted || isSelected) onSelect(label);
          },
          child: RadioItemBox(
            label: label,
            isSelected: isSelected,
            spacer: 10,
          ),
        ),
      ],
    );
  }
}

class InterestsBottomSheet extends HookConsumerWidget {
  const InterestsBottomSheet({super.key});

  static const _max = 7;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vmState = ref.watch(profileViewModelProvider);
    final vmNotifier = ref.read(profileViewModelProvider.notifier);
    final profile = ref.watch(profileNotifierProvider);
    final notifier = ref.read(profileNotifierProvider.notifier);

    final isLoading =
        vmState.isPatchingProfile || vmState.isPatchingPreferences;

    // Local staging to allow cancel/close without committing
    final selected = useState<List<String>>(
      [...(profile.interests ?? const <String>[])],
    );

    void toggle(String hobby) {
      final next = [...selected.value];
      final i = next.indexOf(hobby);
      if (i >= 0) {
        next.removeAt(i);
      } else {
        if (next.length >= _max) return; // enforce cap
        next.add(hobby);
      }
      selected.value = next;
    }

    Future<void> onSave() async {
      // Reflect immediately in in-memory profile state for instant UI updates
      notifier.updateProfileState({
        "interests": selected.value,
      });
      final body = {
        "userId": HiveStorage.userId,
        "interests": selected.value,
      };
      await vmNotifier.patchProfile(
        context,
        body: body,
        toGoBack: false,
      );
      // Stage to preferences notifier so API call path uses your central logic
      ref.read(settingsPreferenceProvider.notifier).updatePreferences({
        SpecialSetting.hobbies: selected.value,
      });
    }

    final isCompleted = selected.value.length >= _max;

    return SafeArea(
      bottom: false,
      child: Container(
        margin: EdgeInsets.only(top: 1.sh * .1.h),
        decoration: BoxDecoration(
          color: context.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.92,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                addVerticalSpacing(15),

                // Header + close
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: CustomText(
                        text: "Hobbies and Interest",
                        fontFamily: "Lato",
                        weight: FontWeight.w700,
                        size: 20.sp,
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(20.r),
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        height: 32.r,
                        width: 32.r,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: context.isDarkMode
                              ? const Color(0xFF2B2B2B)
                              : const Color(0xFFEDEDED),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          "✕",
                          style: GoogleFonts.lato(
                            fontWeight: FontWeight.w600,
                            fontSize: 14.sp,
                            color: context.textColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Counter top-right
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: EdgeInsets.only(top: 4.h),
                    child: Text(
                      "${selected.value.length}/$_max",
                      style: GoogleFonts.lato(
                        fontSize: 12.sp,
                        color: context.textGreyColor,
                      ),
                    ),
                  ),
                ),

                addVerticalSpacing(6),

                // Sections list using InterestItemBox inside a Wrap
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.only(bottom: 5.h, top: 4.h),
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
                              final isSelected = selected.value.contains(hobby);
                              return InterestItemBox(
                                label: hobby,
                                isSelected: isSelected,
                                isCompleted: isCompleted,
                                onSelect: toggle,
                              );
                            }).toList(),
                          ),
                          addVerticalSpacing(16),
                        ],
                      );
                    }).toList(),
                  ),
                ),

                // Sticky Save
                Padding(
                  padding: EdgeInsets.fromLTRB(4.w, 8.h, 4.w, 1.h),
                  child: SwipeBottomStackButton(
                    label: "Save",
                    loading: isLoading,
                    isClickable: selected.value.isNotEmpty,
                    onClick: selected.value.isEmpty ? () {} : onSave,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CommunicationStyleBottomSheet extends HookConsumerWidget {
  const CommunicationStyleBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vmState = ref.watch(profileViewModelProvider);
    final vmNotifier = ref.read(profileViewModelProvider.notifier);
    final profile = ref.watch(profileNotifierProvider);
    final profileNotifier = ref.read(profileNotifierProvider.notifier);

    final isLoading =
        vmState.isPatchingProfile || vmState.isPatchingPreferences;

    final selected = useState<List<String>>(
      [...(profile.communicationStyle ?? const <String>[])],
    );

    void toggle(String value) {
      final next = [...selected.value];
      final i = next.indexOf(value);
      if (i >= 0) {
        next.removeAt(i);
      } else {
        next.add(value);
      }
      selected.value = next;
    }

    Future<void> onSave() async {
      profileNotifier.updateProfileState({
        "communicationStyle": selected.value,
      });

      final body = {
        "userId": HiveStorage.userId,
        "communicationStyle": selected.value,
      };
      await vmNotifier.patchProfile(
        context,
        body: body,
        toGoBack: false,
      );

      ref.read(settingsPreferenceProvider.notifier).updatePreferences({
        SpecialSetting.communicationStyle: selected.value,
      });
    }

    return SafeArea(
      bottom: false,
      child: Container(
        margin: EdgeInsets.only(top: 1.sh * .3.h),
        decoration: BoxDecoration(
          color: context.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.92,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                addVerticalSpacing(15),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: CustomText(
                        text: "Communication Style",
                        fontFamily: "Lato",
                        weight: FontWeight.w700,
                        size: 20.sp,
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(20.r),
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        height: 32.r,
                        width: 32.r,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: context.isDarkMode
                              ? const Color(0xFF2B2B2B)
                              : const Color(0xFFEDEDED),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          "✕",
                          style: GoogleFonts.lato(
                            fontWeight: FontWeight.w600,
                            fontSize: 14.sp,
                            color: context.textColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                addVerticalSpacing(6),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.only(bottom: 5.h, top: 4.h),
                    children: [
                      MultiSelectOptionList(
                        title: "Communication Style",
                        items: [...communicationStyle],
                        activeItems: selected.value,
                        onSelected: toggle,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(4.w, 8.h, 4.w, 1.h),
                  child: SwipeBottomStackButton(
                    label: "Save",
                    loading: isLoading,
                    isClickable: selected.value.isNotEmpty,
                    onClick: selected.value.isEmpty ? () {} : onSave,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
