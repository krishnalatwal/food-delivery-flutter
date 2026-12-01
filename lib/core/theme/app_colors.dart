import 'package:flutter/material.dart';

/// Design tokens — warm & appetising, Swiggy/Zomato-inspired but cleaner.
///
/// Primary is a warm orange-red, secondary a soft amber for ratings /
/// highlights. All screens should use these tokens via [AppTheme],
/// never hard-coded hex values in widgets.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFFE85D2A); // warm orange-red
  static const Color primaryDark = Color(0xFFC94A1D);
  static const Color primarySoft = Color(0xFFFFEDE6);
  static const Color secondary = Color(0xFFFFB020); // amber — ratings, badges
  static const Color accentGreen = Color(0xFF1E9E6A); // veg / success
  static const Color accentRed = Color(0xFFD92D20); // non-veg / danger

  // Light surfaces
  static const Color lightBackground = Color(0xFFFFFBF7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF6EFE9);
  static const Color lightText = Color(0xFF1C1917);
  static const Color lightTextSecondary = Color(0xFF78716C);

  // Dark surfaces
  static const Color darkBackground = Color(0xFF141210);
  static const Color darkSurface = Color(0xFF1F1C1A);
  static const Color darkSurfaceVariant = Color(0xFF2C2825);
  static const Color darkText = Color(0xFFFFFBF7);
  static const Color darkTextSecondary = Color(0xFFA8A29E);
}

/// Spacing scale — use these instead of magic numbers.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  static const double cardRadius = 20;
  static const double chipRadius = 999;
  static const double buttonRadius = 14;
}
