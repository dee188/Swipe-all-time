// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:swipe/core/utils/app_colors.dart';

class MyAppThemes {
  static final lightTheme = ThemeData(
    primaryColor: ThemeColors.primary,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    brightness: Brightness.light,
    appBarTheme: AppBarTheme(
      backgroundColor: ThemeColors.backgroundColor,
      foregroundColor: ThemeColors.darkPrimary,
      elevation: 0,
    ),
    scaffoldBackgroundColor: ThemeColors.backgroundColor,
    hintColor: ThemeColors.textColor,
    cardColor: ThemeColors.textWhiteColor,
    shadowColor: ThemeColors.buttonGreyColor,
    splashColor: ThemeColors.borderColor,
    dividerColor: ThemeColors.dividerColor,
    secondaryHeaderColor: ThemeColors.secondaryColor,
    hoverColor: ThemeColors.greyColor,
    highlightColor: ThemeColors.darkBlackColor,
    canvasColor: ThemeColors.textGreyColor,
    focusColor: ThemeColors.fieldColor,
    disabledColor: ThemeColors.primary,
    unselectedWidgetColor: ThemeColors.ashColor,
    primaryColorDark: ThemeColors.border2Color,
    colorScheme: ColorScheme(
      brightness: Brightness.light,
      primary: ThemeColors.darkBlackColor,
      onPrimary: ThemeColors.labelTextColor,
      secondary: ThemeColors.pictureBoxColor,
      onSecondary: ThemeColors.textBlackColor,
      error: ThemeColors.iconBoxColor,
      onError: ThemeColors.purpleColor,
      surface: ThemeColors.textSecondaryColor,
      onSurface: ThemeColors.unselectedCalendarWhite,
    ),
    dialogTheme: DialogThemeData(backgroundColor: ThemeColors.violetColor),
    tabBarTheme: TabBarThemeData(indicatorColor: ThemeColors.blackColor),
  );

  static final darkTheme = ThemeData(
    primaryColor: ThemeColors.primary,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    brightness: Brightness.dark,
    appBarTheme: AppBarTheme(
      backgroundColor: ThemeColors.darkPrimary,
      foregroundColor: ThemeColors.darkBlackColor,
      elevation: 0,
    ),
    scaffoldBackgroundColor: ThemeColors.darkPrimary,
    hintColor: ThemeColors.textColor,
    cardColor: ThemeColors.textWhiteColor,
    shadowColor: ThemeColors.darkButtonGreyColor,
    splashColor: ThemeColors.darkBorderColor,
    dividerColor: ThemeColors.dividerColor,
    secondaryHeaderColor: ThemeColors.secondaryColor,
    hoverColor: ThemeColors.darkGreyColor,
    highlightColor: ThemeColors.blackWhiteColor,
    canvasColor: ThemeColors.textGreyColor,
    focusColor: ThemeColors.darkFieldColor,
    disabledColor: ThemeColors.darkButtonColor,
    unselectedWidgetColor: ThemeColors.ashColor,
    primaryColorDark: ThemeColors.border2Color,
    colorScheme: ColorScheme(
      brightness: Brightness.dark,
      primary: ThemeColors.buttonTextColor,
      onPrimary: ThemeColors.darkLabelTextColor,
      secondary: ThemeColors.darkPictureBoxColor,
      onSecondary: ThemeColors.darkTextBlackColor,
      error: ThemeColors.darkIconBoxColor,
      onError: ThemeColors.darkPurpleColor,
      surface: ThemeColors.darkTextSecondaryColor,
      onSurface: ThemeColors.unselectedCalendarDark,
    ),
    dialogTheme: DialogThemeData(backgroundColor: ThemeColors.violetColor),
    tabBarTheme: TabBarThemeData(indicatorColor: ThemeColors.darkBlackColor),
  );
}

/// Define an extension on BuildContext
extension AppColorsExtension on BuildContext {
  /// Shortcut for accessing specific colors
  Color get primaryColor => Theme.of(this).primaryColor;
  Color get pageBackgroundColor => isDarkMode
      ? Theme.of(this).scaffoldBackgroundColor
      : Theme.of(this).primaryColor;
  Color get backgroundColor => Theme.of(this).scaffoldBackgroundColor;
  Color get textColor => Theme.of(this).hintColor;
  Color get textWhiteColor => Theme.of(this).cardColor;
  Color get buttonInactiveColor => Theme.of(this).shadowColor;
  Color get borderColor => Theme.of(this).splashColor;
  Color get dividerColor => Theme.of(this).dividerColor;
  Color get secondaryColor => Theme.of(this).secondaryHeaderColor;
  Color get secondaryColor2 => ThemeColors.secondaryColor2;
  Color get greyColor => Theme.of(this).hoverColor;
  Color get blackColor => Theme.of(this).indicatorColor;
  Color get whiteColor => Theme.of(this).highlightColor;
  Color get textGreyColor => Theme.of(this).canvasColor;
  Color get fieldColor => Theme.of(this).focusColor;
  Color get buttonColor => Theme.of(this).disabledColor;
  Color get ashColor => Theme.of(this).unselectedWidgetColor;
  Color get violetColor => Theme.of(this).dialogBackgroundColor;
  Color get border2Color => Theme.of(this).primaryColorDark;
  Color get buttonTextColor => Theme.of(this).colorScheme.primary;
  Color get labelTextColor => Theme.of(this).colorScheme.onPrimary;
  Color get pictureBoxColor => Theme.of(this).colorScheme.secondary;
  Color get textBlackColor => Theme.of(this).colorScheme.onSecondary;
  Color get iconBoxColor => Theme.of(this).colorScheme.error;
  Color get purpleColor => Theme.of(this).colorScheme.onError;
  Color get unSelectedDayColor => Theme.of(this).colorScheme.onSurface;
  Color get textSecondaryColor => Theme.of(this).colorScheme.surface;
}
