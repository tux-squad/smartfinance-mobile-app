import 'package:flutter/material.dart';

/// Official SmartFinance Drive color palette tokens.
abstract final class AppColors {
  // Brand identity
  static const Color brandNavy = Color(0xFF09152E);
  static const Color brandPrimary = Color(0xFF132756);
  static const Color brandAccent = Color(0xFF0284C7);

  // Primary scale (50 - 950)
  static const Color primary50 = Color(0xFFEFF6FF);
  static const Color primary100 = Color(0xFFDBEAFE);
  static const Color primary200 = Color(0xFFBFDBFE);
  static const Color primary300 = Color(0xFF93C5FD);
  static const Color primary400 = Color(0xFF3B82F6);
  static const Color primary500 = Color(0xFF1D4ED8);
  static const Color primary600 = Color(0xFF1E40AF);
  static const Color primary700 = Color(0xFF1E3A8A);
  static const Color primary800 = Color(0xFF132756);
  static const Color primary900 = Color(0xFF09152E);
  static const Color primary950 = Color(0xFF050C1B);

  // Light & dark surfaces
  static const Color surface0 = Color(0xFFFFFFFF);
  static const Color surface50 = Color(0xFFF8FAFC);
  static const Color surface100 = Color(0xFFF1F5F9);
  static const Color surface200 = Color(0xFFE2E8F0);
  static const Color surface700 = Color(0xFF334155);
  static const Color surface800 = Color(0xFF1E293B);
  static const Color surface900 = Color(0xFF0F172A);
  static const Color surface950 = Color(0xFF020617);

  // Semantic colors
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldSurface = Color(0xFFD1FAE5);
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberSurface = Color(0xFFFEF3C7);
  static const Color red = Color(0xFFEF4444);
  static const Color roseSurface = Color(0xFFFFE4E6);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color indigo = Color(0xFF6366F1);
  static const Color sky = Color(0xFF0EA5E9);
}

/// Theme extension exposing SmartFinance Drive brand and semantic tokens.
@immutable
class SmartFinanceColors extends ThemeExtension<SmartFinanceColors> {
  const SmartFinanceColors({
    required this.brandNavy,
    required this.brandPrimary,
    required this.brandAccent,
    required this.success,
    required this.successSurface,
    required this.warning,
    required this.warningSurface,
    required this.danger,
    required this.dangerSurface,
    required this.scoringPurple,
    required this.scoringIndigo,
    required this.scoringSky,
  });

  final Color brandNavy;
  final Color brandPrimary;
  final Color brandAccent;
  final Color success;
  final Color successSurface;
  final Color warning;
  final Color warningSurface;
  final Color danger;
  final Color dangerSurface;
  final Color scoringPurple;
  final Color scoringIndigo;
  final Color scoringSky;

  static const light = SmartFinanceColors(
    brandNavy: AppColors.brandNavy,
    brandPrimary: AppColors.brandPrimary,
    brandAccent: AppColors.brandAccent,
    success: AppColors.emerald,
    successSurface: AppColors.emeraldSurface,
    warning: AppColors.amber,
    warningSurface: AppColors.amberSurface,
    danger: AppColors.red,
    dangerSurface: AppColors.roseSurface,
    scoringPurple: AppColors.purple,
    scoringIndigo: AppColors.indigo,
    scoringSky: AppColors.sky,
  );

  static const dark = SmartFinanceColors(
    brandNavy: AppColors.brandNavy,
    brandPrimary: AppColors.primary400,
    brandAccent: AppColors.sky,
    success: AppColors.emerald,
    successSurface: Color(0xFF064E3B),
    warning: AppColors.amber,
    warningSurface: Color(0xFF78350F),
    danger: AppColors.red,
    dangerSurface: Color(0xFF7F1D1D),
    scoringPurple: AppColors.purple,
    scoringIndigo: AppColors.indigo,
    scoringSky: AppColors.sky,
  );

  @override
  SmartFinanceColors copyWith({
    Color? brandNavy,
    Color? brandPrimary,
    Color? brandAccent,
    Color? success,
    Color? successSurface,
    Color? warning,
    Color? warningSurface,
    Color? danger,
    Color? dangerSurface,
    Color? scoringPurple,
    Color? scoringIndigo,
    Color? scoringSky,
  }) {
    return SmartFinanceColors(
      brandNavy: brandNavy ?? this.brandNavy,
      brandPrimary: brandPrimary ?? this.brandPrimary,
      brandAccent: brandAccent ?? this.brandAccent,
      success: success ?? this.success,
      successSurface: successSurface ?? this.successSurface,
      warning: warning ?? this.warning,
      warningSurface: warningSurface ?? this.warningSurface,
      danger: danger ?? this.danger,
      dangerSurface: dangerSurface ?? this.dangerSurface,
      scoringPurple: scoringPurple ?? this.scoringPurple,
      scoringIndigo: scoringIndigo ?? this.scoringIndigo,
      scoringSky: scoringSky ?? this.scoringSky,
    );
  }

  @override
  SmartFinanceColors lerp(
    covariant ThemeExtension<SmartFinanceColors>? other,
    double t,
  ) {
    if (other is! SmartFinanceColors) return this;
    return SmartFinanceColors(
      brandNavy: Color.lerp(brandNavy, other.brandNavy, t)!,
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      brandAccent: Color.lerp(brandAccent, other.brandAccent, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSurface: Color.lerp(successSurface, other.successSurface, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSurface: Color.lerp(warningSurface, other.warningSurface, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSurface: Color.lerp(dangerSurface, other.dangerSurface, t)!,
      scoringPurple: Color.lerp(scoringPurple, other.scoringPurple, t)!,
      scoringIndigo: Color.lerp(scoringIndigo, other.scoringIndigo, t)!,
      scoringSky: Color.lerp(scoringSky, other.scoringSky, t)!,
    );
  }
}
