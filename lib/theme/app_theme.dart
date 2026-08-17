import 'package:flutter/material.dart';
import 'app_colors.dart';

/// The set of selectable app themes (Settings > Theme).
enum AppThemeStyle { midnight, aurora, sunset }

extension AppThemeStyleX on AppThemeStyle {
  String get label {
    switch (this) {
      case AppThemeStyle.midnight:
        return 'Midnight (Purple/Blue)';
      case AppThemeStyle.aurora:
        return 'Aurora (Green/Blue)';
      case AppThemeStyle.sunset:
        return 'Sunset (Pink/Orange)';
    }
  }

  List<Color> get accents {
    switch (this) {
      case AppThemeStyle.midnight:
        return [AppColors.neonPurple, AppColors.neonBlue];
      case AppThemeStyle.aurora:
        return [AppColors.neonGreen, AppColors.neonBlue];
      case AppThemeStyle.sunset:
        return [AppColors.neonPink, AppColors.neonOrange];
    }
  }

  LinearGradient get gradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: accents,
      );

  Color get primary => accents.first;
}

class AppTheme {
  AppTheme._();

  static ThemeData themeFor(AppThemeStyle style) {
    final base = ThemeData.dark(useMaterial3: true);
    final primary = style.primary;

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bgPrimary,
      primaryColor: primary,
      colorScheme: base.colorScheme.copyWith(
        primary: primary,
        secondary: style.accents.last,
        surface: AppColors.surface,
        error: AppColors.neonRed,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        hintStyle: const TextStyle(color: AppColors.textMuted),
      ),
      dividerColor: Colors.white10,
      splashFactory: InkRipple.splashFactory,
    );
  }
}
