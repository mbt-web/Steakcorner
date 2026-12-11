import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.green,
      primary: AppColors.green,
      secondary: AppColors.yellow,
      surface: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bg,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.green,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(color: AppColors.green, fontSize: 20, fontWeight: FontWeight.w800),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating, backgroundColor: AppColors.green),
      splashFactory: InkRipple.splashFactory,
    );
  }

  /// Serif headline style ("Real Steaks. Everyday Prices.").
  static const TextStyle headline = TextStyle(
    fontFamily: 'serif',
    fontFamilyFallback: ['Georgia', 'Times New Roman'],
    fontWeight: FontWeight.w700,
    fontSize: 26,
    height: 1.05,
    color: AppColors.green,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: 'serif',
    fontFamilyFallback: ['Georgia', 'Times New Roman'],
    fontWeight: FontWeight.w700,
    fontSize: 21,
    color: AppColors.green,
  );
}
