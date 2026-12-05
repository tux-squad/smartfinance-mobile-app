import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Material 3 light and dark themes for SmartFinance Drive.
abstract final class AppTheme {
  static ThemeData get lightTheme => _buildTheme(Brightness.light);

  static ThemeData get darkTheme => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = isDark
        ? const ColorScheme.dark(
            primary: AppColors.primary400,
            onPrimary: AppColors.surface0,
            primaryContainer: AppColors.primary800,
            onPrimaryContainer: AppColors.primary100,
            secondary: AppColors.brandAccent,
            onSecondary: AppColors.surface0,
            surface: AppColors.surface900,
            onSurface: AppColors.surface50,
            surfaceContainerLowest: AppColors.surface950,
            surfaceContainerLow: AppColors.surface900,
            surfaceContainer: AppColors.surface800,
            outline: AppColors.surface700,
            error: AppColors.red,
            onError: AppColors.surface0,
          )
        : const ColorScheme.light(
            primary: AppColors.brandPrimary,
            onPrimary: AppColors.surface0,
            primaryContainer: AppColors.primary100,
            onPrimaryContainer: AppColors.primary900,
            secondary: AppColors.brandAccent,
            onSecondary: AppColors.surface0,
            surface: AppColors.surface0,
            onSurface: AppColors.brandNavy,
            surfaceContainerLowest: AppColors.surface0,
            surfaceContainerLow: AppColors.surface50,
            surfaceContainer: AppColors.surface100,
            outline: AppColors.surface200,
            error: AppColors.red,
            onError: AppColors.surface0,
          );

    final baseTextTheme = ThemeData(brightness: brightness).textTheme;
    final textTheme = baseTextTheme.apply(
      fontFamily: GoogleFonts.inter().fontFamily,
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor:
          isDark ? AppColors.surface950 : AppColors.surface50,
      fontFamily: GoogleFonts.inter().fontFamily,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.brandNavy,
        foregroundColor: AppColors.surface0,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: isDark ? AppColors.surface900 : AppColors.surface0,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: colorScheme.outline),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          side: BorderSide(color: colorScheme.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.surface800 : AppColors.surface0,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? AppColors.surface900 : AppColors.surface0,
        indicatorColor: colorScheme.primaryContainer,
      ),
      extensions: [
        isDark ? SmartFinanceColors.dark : SmartFinanceColors.light,
      ],
    );
  }
}
