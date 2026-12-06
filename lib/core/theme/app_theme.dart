import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_colors.dart';

/// Light + dark [ThemeData] built on Material 3.
///
/// The [ColorScheme] comes from the OS on Android 12+ when a dynamic
/// scheme is supplied (Material You — the palette follows the wallpaper
/// tones, via `dynamic_color`); otherwise it is built from the brand
/// seed below. Typography is deliberately simple for the starter: the
/// system font stack with a clear display / title / body scale. Swap in
/// a custom font (e.g. via `google_fonts`) in one place here when you
/// want to.
abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  /// Light theme, optionally built from a dynamic (wallpaper) scheme.
  static ThemeData lightWithDynamic([ColorScheme? dynamicScheme]) =>
      _build(Brightness.light, dynamicScheme);

  /// Dark theme, optionally built from a dynamic (wallpaper) scheme.
  static ThemeData darkWithDynamic([ColorScheme? dynamicScheme]) =>
      _build(Brightness.dark, dynamicScheme);

  static ThemeData _build(Brightness brightness, [ColorScheme? dynamicScheme]) {
    final isLight = brightness == Brightness.light;
    // Dynamic scheme wins when the OS provides one; the brand seed is
    // the fallback (older Android, iOS, desktop, and tests).
    final scheme =
        dynamicScheme ??
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: brightness,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
        );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isLight
          ? AppColors.lightBackground
          : AppColors.darkBackground,
    );
    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displaySmall: base.textTheme.displaySmall?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      // Note: Card styling is left to the default Material 3 CardTheme
      // on purpose — CardTheme's type changed across Flutter 3.22–3.27+,
      // and cards already get their radius from cards.dart.
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          // Follows the scheme's primary (brand orange by default,
          // wallpaper tone on Android 12+) so the CTA never fights
          // the dynamic palette.
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight
            ? AppColors.lightSurfaceVariant
            : AppColors.darkSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isLight
            ? AppColors.lightSurface
            : AppColors.darkSurface,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: isLight
            ? AppColors.lightBackground
            : AppColors.darkBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
    );
  }
}

/// User-overridable theme mode (System / Light / Dark), used by Profile.
final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
      (ref) => ThemeModeNotifier(),
    );

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system);
  void set(ThemeMode mode) => state = mode;
}
