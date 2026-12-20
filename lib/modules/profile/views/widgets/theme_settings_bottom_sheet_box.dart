import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../config/theme/app_theme.dart';
import '../../../../config/theme/theme_provider.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';

///
///
///
class ThemeSettingsBottomSheetBox extends ConsumerWidget {
  const ThemeSettingsBottomSheetBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode themeState = ref.watch(appThemeProvider);
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Align(
          //   alignment: Alignment.centerLeft,
          //   child: CustomText(
          //     text: "Appearance",
          //     weight: FontWeight.w500,
          //     fontFamily: "Lato",
          //     size: 32,
          //     color: context.blackColor,
          //   ),
          // ),
          // addVerticalSpacing(10),

          GestureDetector(
            onTap: () {
              ref
                  .read(
                    appThemeProvider.notifier,
                  )
                  .updateTheme(
                    AppThemeMode.system,
                  );
            },
            child: Container(
              color: Colors.transparent,
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          CustomText(
                            text: "Same as device",
                            size: 16,
                            fontFamily: "Lato",
                          ),
                          addVerticalSpacing(5),
                          CustomText(
                            text:
                                "Uses light & dark mode depending on your device settings",
                            size: 16,
                            color: context.textGreyColor,
                            fontFamily: "Lato",
                          ),
                        ])),
                    addHorizontalSpacing(10),
                    RadioCheck(
                      isSelected: themeState == ThemeMode.system,
                    )
                  ]),
            ),
          ),
          addVerticalSpacing(20),
          GestureDetector(
            onTap: () {
              ref
                  .read(
                    appThemeProvider.notifier,
                  )
                  .updateTheme(
                    AppThemeMode.light,
                  );
            },
            child: Container(
              height: 35,
              color: Colors.transparent,
              width: double.infinity,
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: CustomText(
                        text: "Light mode",
                        size: 16,
                        fontFamily: "Lato",
                      ),
                    ),
                    addHorizontalSpacing(10),
                    RadioCheck(
                      isSelected: themeState == ThemeMode.light,
                    )
                  ]),
            ),
          ),
          addVerticalSpacing(20),
          GestureDetector(
            onTap: () {
              ref
                  .read(
                    appThemeProvider.notifier,
                  )
                  .updateTheme(
                    AppThemeMode.dark,
                  );
            },
            child: Container(
              height: 35,
              color: Colors.transparent,
              width: double.infinity,
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: CustomText(
                        text: "Dark mode",
                        size: 16,
                        fontFamily: "Lato",
                      ),
                    ),
                    addHorizontalSpacing(10),
                    RadioCheck(
                      isSelected: themeState == ThemeMode.dark,
                    )
                  ]),
            ),
          ),
        ]);
  }
}

class RadioCheck extends StatelessWidget {
  final bool isSelected;
  const RadioCheck({
    super.key,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 17,
      width: 17,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          color: isSelected
              ? context.isDarkMode
                  ? context.blackColor
                  : context.violetColor
              : null,
          border: Border.all(
            width: 2,
            color: HexColor(
              "#98a2b3",
            ),
          )),
    );
  }
}
