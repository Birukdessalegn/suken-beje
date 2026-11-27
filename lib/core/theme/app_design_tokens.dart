import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:suken_beje/core/theme/app_colors.dart';

/// Consistent spacing scale across Suken Beje.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

/// Consistent 16–20px border radii across Suken Beje.
abstract final class AppRadius {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 18;
  static const double xl = 20;
  static const double pill = 999;
}

/// Minimal, purposeful elevation tokens (avoiding heavy shadows).
abstract final class AppShadows {
  static List<BoxShadow> get card => [
        BoxShadow(
          color: AppColors.textDarkNavy.withValues(alpha: 0.03),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get elevated => [
        BoxShadow(
          color: AppColors.primaryPurple.withValues(alpha: 0.14),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];
}

/// Typography system using Manrope (English) and Noto Sans Ethiopic (Amharic).
abstract final class AppTypography {
  static TextTheme textTheme({String localeCode = 'en'}) {
    final base = localeCode == 'am'
        ? GoogleFonts.notoSansEthiopicTextTheme()
        : GoogleFonts.manropeTextTheme();

    final themed = base.apply(
      bodyColor: AppColors.textDarkNavy,
      displayColor: AppColors.textDarkNavy,
    );

    return themed.copyWith(
      headlineLarge: themed.headlineLarge?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: AppColors.textDarkNavy,
        letterSpacing: -0.6,
        height: 1.2,
      ),
      headlineMedium: themed.headlineMedium?.copyWith(
        fontSize: 23,
        fontWeight: FontWeight.w700,
        color: AppColors.textDarkNavy,
        letterSpacing: -0.4,
        height: 1.25,
      ),
      titleLarge: themed.titleLarge?.copyWith(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: AppColors.textDarkNavy,
        letterSpacing: -0.2,
      ),
      titleMedium: themed.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textDarkNavy,
      ),
      bodyLarge: themed.bodyLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: AppColors.textDarkNavy,
        height: 1.45,
      ),
      bodyMedium: themed.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        height: 1.45,
      ),
      bodySmall: themed.bodySmall?.copyWith(
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
      ),
    );
  }
}
