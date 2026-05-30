import 'dart:io' show Platform;
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  /// Defaults to system brightness so the splash screen matches before
  /// settings load; overridden in BingeStudyApp.build() from settingsProvider.
  static bool isDark = PlatformDispatcher.instance.platformBrightness == Brightness.dark;

  // Primary Colors (theme-aware: neon for dark, toned for light)
  static Color get primaryCyan => isDark ? Colors.cyanAccent : const Color(0xFF00ACC1);
  static Color get primaryPurple => isDark ? Colors.purpleAccent : const Color(0xFF8E24AA);
  static Color get primaryAmber => isDark ? Colors.amberAccent : const Color(0xFFFF8F00);
  static Color get primaryOrange => isDark ? Colors.orangeAccent : const Color(0xFFEF6C00);
  static Color get primaryGreen => isDark ? Colors.greenAccent : const Color(0xFF2E7D32);
  static Color get primaryRed => isDark ? Colors.redAccent : const Color(0xFFD32F2F);
  static Color get primaryBlue => isDark ? Colors.blueAccent : const Color(0xFF1565C0);
  static Color get primaryPink => isDark ? Colors.pinkAccent : const Color(0xFFC2185B);
  static Color get primaryYellow => isDark ? Colors.yellowAccent : const Color(0xFFF9A825);

  // Semantic Colors (theme-aware via primary getters)
  static Color get success => primaryGreen;
  static Color get warning => primaryOrange;
  static Color get error => primaryRed;
  static Color get info => primaryCyan;

  // Background & Surface (theme-aware)
  static Color get background => isDark ? Colors.black : Colors.white;
  static Color get surface => isDark ? const Color(0xFF1A1A2E) : Colors.white;
  static Color get sheetBackground => isDark ? const Color(0xFF0D0D10) : Colors.white;

  // Text Colors (theme-aware)
  static Color get textPrimary => isDark ? Colors.white : const Color(0xFF1A1A2E);
  static Color get textSecondary => isDark ? const Color(0xB3FFFFFF) : const Color(0xB81A1A2E);
  static Color get textTertiary => isDark ? const Color(0x99FFFFFF) : const Color(0x8C1A1A2E);
  static Color get textDisabled => isDark ? const Color(0x4DFFFFFF) : const Color(0x4D1A1A2E);

  // Border Colors (theme-aware)
  static Color get borderLight => isDark ? const Color(0x1AFFFFFF) : const Color(0x1F1A1A2E);
  static Color get borderMedium => isDark ? const Color(0x26FFFFFF) : const Color(0x2E1A1A2E);

  static Color get overlay => isDark ? Colors.white : const Color(0xFF9090A8);

  // XP/Level Colors (unchanged between themes)
  static const Color xpPrimary = Color(0xFF6366F1);
  static const Color xpSecondary = Color(0xFF8B5CF6);

  // Confetti Colors (unchanged)
  static const List<Color> confettiColors = [
    Colors.green,
    Colors.blue,
    Colors.pink,
    Colors.orange,
    Colors.purple,
  ];

  // Roadmap Category Colors (unchanged)
  static const Map<String, Color> categoryColors = {
    'Exams': Color(0xFF4FA3FF), // Blue
    'Mathematics': Color(0xFF00D9FF), // Cyan
    'Science': Color(0xFF7B61FF), // Purple
    'Humanities': Color(0xFFFFB800), // Amber
    'Languages': Color(0xFF00C853), // Green
    'Technology': Color(0xFFFF6B9D), // Pink
    'Business': Color(0xFFFF9500), // Orange
    'Social Sciences': Color(0xFFE040FB), // Light Purple
  };

  static Color getCategoryColor(String category) =>
      categoryColors[category] ?? primaryCyan;

  // Exam card color palette (unchanged)
  static const List<Color> examColors = [
    Color(0xFF7B61FF), // Purple
    Color(0xFF00E5FF), // Cyan
    Color(0xFFFFB800), // Amber
    Color(0xFF00C853), // Green
    Color(0xFFFF6B9D), // Pink
    Color(0xFFFF9500), // Orange
    Color(0xFF4FA3FF), // Blue
    Color(0xFFFF5A5A), // Red
  ];

  static Color getExamColor(int index) =>
      examColors[index.clamp(0, examColors.length - 1)];

  // Glassmorphism blur (simplified to 2 levels)
  static const double blurLight = 8.0; // Cards and subtle elements
  static const double blurMedium = 15.0; // Nav bar and modals

  // Border radius (simplified to 4 levels)
  static const double radiusSmall = 8.0; // Chips, badges, small buttons
  static const double radiusMedium = 12.0; // Cards, inputs, dialogs
  static const double radiusLarge = 16.0; // Large cards, sheets
  static const double radiusFull = 100.0; // Pills, circular elements

  // Common BorderRadius objects (const for performance)
  static const BorderRadius borderRadiusSmall =
      BorderRadius.all(Radius.circular(radiusSmall));
  static const BorderRadius borderRadiusMedium =
      BorderRadius.all(Radius.circular(radiusMedium));
  static const BorderRadius borderRadiusLarge =
      BorderRadius.all(Radius.circular(radiusLarge));

  // Spacing constants
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 12.0;
  static const double spacingLg = 16.0;
  static const double spacingXl = 20.0;
  static const double spacingXxl = 24.0;

  // Pre-built vertical spacing widgets (const for performance)
  static const SizedBox verticalSpaceXs = SizedBox(height: spacingXs);
  static const SizedBox verticalSpaceSm = SizedBox(height: spacingSm);
  static const SizedBox verticalSpaceMd = SizedBox(height: spacingMd);
  static const SizedBox verticalSpaceLg = SizedBox(height: spacingLg);
  static const SizedBox verticalSpaceXl = SizedBox(height: spacingXl);
  static const SizedBox verticalSpaceXxl = SizedBox(height: spacingXxl);

  // Pre-built horizontal spacing widgets (const for performance)
  static const SizedBox horizontalSpaceXs = SizedBox(width: spacingXs);
  static const SizedBox horizontalSpaceSm = SizedBox(width: spacingSm);
  static const SizedBox horizontalSpaceMd = SizedBox(width: spacingMd);
  static const SizedBox horizontalSpaceLg = SizedBox(width: spacingLg);
  static const SizedBox horizontalSpaceXl = SizedBox(width: spacingXl);
  static const SizedBox horizontalSpaceXxl = SizedBox(width: spacingXxl);

  // Common padding presets
  static const EdgeInsets paddingAllXs = EdgeInsets.all(spacingXs);
  static const EdgeInsets paddingAllSm = EdgeInsets.all(spacingSm);
  static const EdgeInsets paddingAllMd = EdgeInsets.all(spacingMd);
  static const EdgeInsets paddingAllLg = EdgeInsets.all(spacingLg);
  static const EdgeInsets paddingAllXl = EdgeInsets.all(spacingXl);

  static const EdgeInsets paddingHorizontalMd =
      EdgeInsets.symmetric(horizontal: spacingMd);
  static const EdgeInsets paddingHorizontalLg =
      EdgeInsets.symmetric(horizontal: spacingLg);
  static const EdgeInsets paddingVerticalMd =
      EdgeInsets.symmetric(vertical: spacingMd);
  static const EdgeInsets paddingVerticalLg =
      EdgeInsets.symmetric(vertical: spacingLg);

  // Layout heights (for consistent spacing with system UI)
  static const double headerHeight = 56.0; // Standard toolbar height
  static const double bottomNavHeight = 80.0; // Bottom navigation/action area
  static const double contentPaddingTop =
      60.0; // Space below header for content
  static const double contentPaddingBottom =
      100.0; // Space above bottom nav for content

  // Icon sizes
  static const double iconSizeXs = 12.0;
  static const double iconSizeSm = 16.0;
  static const double iconSizeMd = 20.0;
  static const double iconSizeLg = 24.0;
  static const double iconSizeXl = 32.0;
  static const double iconSizeXxl = 48.0;

  // Component heights
  static const double buttonHeight = 48.0;
  static const double buttonHeightSmall = 36.0;
  static const double inputHeight = 48.0;
  static const double chipHeight = 32.0;
  static const double listItemHeight = 56.0;

  // Avatar sizes
  static const double avatarSizeXs = 24.0;
  static const double avatarSizeSm = 36.0;
  static const double avatarSizeMd = 48.0;
  static const double avatarSizeLg = 80.0;
  static const double avatarSizeXl = 120.0;

  // Photo/file size limits
  static const int maxPhotoSizeBytes = 5 * 1024 * 1024; // 5MB

  // Animation durations
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);

  // Get color with opacity (helper to reduce verbosity)
  static Color withOpacity(Color color, double opacity) =>
      color.withValues(alpha: opacity);

  // Trophy tier colors (unchanged)
  static const Color bronzeColor = Color(0xFFCD7F32);
  static const Color silverColor = Color(0xFFC0C0C0);
  static const Color goldColor = Color(0xFFFFD700);
  static const Color platinumColor = Color(0xFFE5E4E2);

  /// Empty in dark theme (glassmorphism handles elevation).
  static List<BoxShadow> get cardShadow => isDark
      ? const []
      : const [
          BoxShadow(
            color: Color(0x0A000000),
            offset: Offset(0, 1),
            blurRadius: 3,
          ),
          BoxShadow(
            color: Color(0x05000000),
            offset: Offset(0, 2),
            blurRadius: 8,
          ),
        ];

  static List<BoxShadow> get elevatedShadow => isDark
      ? const []
      : const [
          BoxShadow(
            color: Color(0x0F000000),
            offset: Offset(0, 2),
            blurRadius: 8,
          ),
          BoxShadow(
            color: Color(0x08000000),
            offset: Offset(0, 4),
            blurRadius: 16,
          ),
        ];

  // Common opacities (const for performance)
  static const double opacityHigh = 0.8;
  static const double opacityMedium = 0.6;
  static const double opacityLow = 0.4;
  static const double opacityVeryLow = 0.15;
  static const double opacitySuperLow = 0.08;
  static const double opacityBorder = 0.1;
  static const double opacityOverlay = 0.05;

  /// Overridden by main.dart per platform (iOS: SF Pro Display, Android: Inter).
  static String fontFamily = _defaultFontFamily;
  static String get _defaultFontFamily =>
      Platform.isIOS ? '.SF Pro Display' : 'Inter';

  // Common text styles (getters — color is theme-dependent)
  static TextStyle get headingLarge => TextStyle(
    fontFamily: fontFamily,
    color: textPrimary,
    fontSize: 24,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.5,
  );

  static TextStyle get headingMedium => TextStyle(
    fontFamily: fontFamily,
    color: textPrimary,
    fontSize: 20,
    fontWeight: FontWeight.bold,
  );

  static TextStyle get headingSmall => TextStyle(
    fontFamily: fontFamily,
    color: textPrimary,
    fontSize: 16,
    fontWeight: FontWeight.bold,
  );

  static TextStyle get bodyLarge => TextStyle(
    fontFamily: fontFamily,
    color: textPrimary,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  static TextStyle get bodyMedium => TextStyle(
    fontFamily: fontFamily,
    color: textPrimary,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  static TextStyle get bodySmall => TextStyle(
    fontFamily: fontFamily,
    color: textTertiary,
    fontSize: 12,
  );

  static TextStyle get caption => TextStyle(
    fontFamily: fontFamily,
    color: textDisabled,
    fontSize: 11,
  );

  // Common decorations
  static BoxDecoration glassDecoration({
    double borderRadius = radiusLarge,
    Color? accentColor,
  }) =>
      BoxDecoration(
        color: isDark
            ? const Color(0x0AFFFFFF) // 4% white
            : Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: accentColor?.withValues(alpha: 0.12) ?? borderLight,
          width: 1,
        ),
        boxShadow: cardShadow,
      );

  // Gradient presets
  static const LinearGradient xpGradient = LinearGradient(
    colors: [xpPrimary, xpSecondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

}

class GlassDecoration {
  GlassDecoration._();

  static BoxDecoration standard({
    Color? accentColor,
    double borderRadius = AppTheme.radiusMedium,
    double borderOpacity = 0.1,
    double fillOpacity = 0.05,
  }) {
    if (AppTheme.isDark) {
      final color = accentColor ?? Colors.white;
      return BoxDecoration(
        color: color.withValues(alpha: fillOpacity),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: color.withValues(alpha: borderOpacity),
        ),
      );
    } else {
      return BoxDecoration(
        color: accentColor?.withValues(alpha: fillOpacity) ?? AppTheme.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.cardShadow,
      );
    }
  }

  static BoxDecoration card({
    required Color accentColor,
    double borderRadius = AppTheme.radiusMedium,
    bool isSelected = false,
  }) {
    return BoxDecoration(
      color: accentColor.withValues(alpha: isSelected ? 0.12 : 0.06),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: accentColor.withValues(alpha: isSelected ? 0.3 : 0.15),
        width: 1,
      ),
      boxShadow: AppTheme.cardShadow,
    );
  }

  static BoxDecoration surface({
    double borderRadius = AppTheme.radiusMedium,
    double opacity = 0.06,
  }) {
    return BoxDecoration(
      color: AppTheme.isDark
          ? Colors.white.withValues(alpha: opacity)
          : AppTheme.surface,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: AppTheme.borderLight),
      boxShadow: AppTheme.cardShadow,
    );
  }
}
