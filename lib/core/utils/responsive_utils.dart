import 'package:flutter/material.dart';

class ResponsiveUtils {
  ResponsiveUtils._();

  static const double breakpointXs = 320.0;
  static const double breakpointSm = 360.0;
  static const double breakpointMd = 450.0;
  static const double breakpointLg = 600.0;

  static double screenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double screenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;

  static ScreenSize getScreenSize(BuildContext context) {
    final width = screenWidth(context);
    if (width < breakpointXs) return ScreenSize.extraSmall;
    if (width < breakpointSm) return ScreenSize.small;
    if (width < breakpointMd) return ScreenSize.medium;
    if (width < breakpointLg) return ScreenSize.large;
    return ScreenSize.extraLarge;
  }

  static T adaptiveValue<T>(
    BuildContext context, {
    T? xs,
    T? sm,
    required T md,
    T? lg,
  }) {
    final size = getScreenSize(context);
    return switch (size) {
      ScreenSize.extraSmall => xs ?? sm ?? md,
      ScreenSize.small => sm ?? md,
      ScreenSize.medium => md,
      ScreenSize.large || ScreenSize.extraLarge => lg ?? md,
    };
  }

  static double horizontalPadding(BuildContext context) => adaptiveValue(
        context,
        xs: 12.0,
        sm: 14.0,
        md: 16.0,
        lg: 24.0,
      );

  static double navBarHeight(BuildContext context) => adaptiveValue(
        context,
        xs: 60.0,
        sm: 64.0,
        md: 68.0,
        lg: 72.0,
      );

  static int gridCrossAxisCount(BuildContext context) {
    final width = screenWidth(context);
    if (width < breakpointXs) return 1;
    if (width < breakpointLg) return 2;
    return 3;
  }

  static double gridSpacing(BuildContext context) => adaptiveValue(
        context,
        xs: 8.0,
        sm: 10.0,
        md: 12.0,
        lg: 16.0,
      );

  static double gridAspectRatio(BuildContext context) => adaptiveValue(
        context,
        xs: 0.85,
        sm: 0.88,
        md: 0.9,
        lg: 0.95,
      );

  static double logoSize(BuildContext context) => adaptiveValue(
        context,
        xs: 100.0,
        sm: 120.0,
        md: 140.0,
        lg: 160.0,
      );

  static double navBarWidth(BuildContext context) {
    final width = screenWidth(context);
    return adaptiveValue<double>(
      context,
      xs: width * 0.96,
      sm: width * 0.93,
      md: width * 0.90,
      lg: 420.0,
    );
  }
}

enum ScreenSize {
  extraSmall,
  small,
  medium,
  large,
  extraLarge,
}
