/// Responsive helper utilities for adaptive layouts
class ResponsiveHelper {
  // Breakpoint constants
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  /// Check if the current width is considered mobile (phone)
  static bool isMobile(double width) => width < mobileBreakpoint;

  /// Check if the current width is considered tablet
  static bool isTablet(double width) =>
      width >= mobileBreakpoint && width < tabletBreakpoint;

  /// Check if the current width is considered desktop
  static bool isDesktop(double width) => width >= tabletBreakpoint;

  /// Get responsive padding based on available width
  /// - Mobile: 16-20px
  /// - Tablet: 24-32px
  /// - Desktop: 32-48px
  static double getResponsivePadding(double width, {double multiplier = 1.0}) {
    if (isMobile(width)) {
      return 20.0 * multiplier;
    } else if (isTablet(width)) {
      return 28.0 * multiplier;
    } else {
      return 40.0 * multiplier;
    }
  }

  /// Get responsive font size based on available width
  /// Scales the base size for larger screens
  static double getResponsiveFontSize(double width, double baseSize) {
    if (isMobile(width)) {
      return baseSize;
    } else if (isTablet(width)) {
      return baseSize * 1.1;
    } else {
      return baseSize * 1.2;
    }
  }

  /// Get responsive spacing based on available width
  static double getResponsiveSpacing(double width, double baseSpacing) {
    if (isMobile(width)) {
      return baseSpacing;
    } else if (isTablet(width)) {
      return baseSpacing * 1.2;
    } else {
      return baseSpacing * 1.4;
    }
  }

  /// Get responsive container width with max constraints
  /// Useful for centering content on large screens
  static double getResponsiveContainerWidth(
    double availableWidth, {
    double mobileMax = double.infinity,
    double tabletMax = 700,
    double desktopMax = 900,
  }) {
    if (isMobile(availableWidth)) {
      return availableWidth.clamp(0, mobileMax);
    } else if (isTablet(availableWidth)) {
      return availableWidth.clamp(0, tabletMax);
    } else {
      return availableWidth.clamp(0, desktopMax);
    }
  }

  /// Get responsive height percentage
  /// Returns a height value as a percentage of available height
  static double getResponsiveHeight(
    double availableHeight,
    double percentage, {
    double? min,
    double? max,
  }) {
    double height = availableHeight * percentage;
    if (min != null) height = height.clamp(min, double.infinity);
    if (max != null) height = height.clamp(0, max);
    return height;
  }

  /// Get number of columns for grid layouts based on width
  static int getGridColumnCount(double width) {
    if (isMobile(width)) {
      return 2;
    } else if (isTablet(width)) {
      return 3;
    } else {
      return 4;
    }
  }

  /// Get responsive border radius
  static double getResponsiveBorderRadius(double width, double baseRadius) {
    if (isMobile(width)) {
      return baseRadius;
    } else if (isTablet(width)) {
      return baseRadius * 1.2;
    } else {
      return baseRadius * 1.4;
    }
  }
}
