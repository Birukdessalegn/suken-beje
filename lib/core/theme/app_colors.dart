import 'package:flutter/material.dart';

/// Centralized color tokens for Suken Beje (ሱቄን በእጄ).
abstract final class AppColors {
  // Primary Brand Colors
  static const Color primaryPurple = Color(0xFF6B4EFF);
  static const Color secondaryPurple = Color(0xFF4D2BCB);
  static const Color primaryPurpleDark = Color(0xFF4D2BCB);
  static const Color primaryPurpleLight = Color(0xFF8E78FF);

  // Surface & Background Colors
  static const Color backgroundWhite = Color(0xFFF8F7FC);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color surfaceLightPurple = Color(0xFFF2EEFF);
  static const Color surfaceSubtlePurple = Color(0xFFE7E0FF);

  // Text Colors
  static const Color textDarkNavy = Color(0xFF191735);
  static const Color textSecondary = Color(0xFF77758E);
  static const Color textMuted = Color(0xFF9C9AB0);

  // Semantic / Status Colors
  static const Color positiveGreen = Color(0xFF16A36A);
  static const Color positiveGreenBg = Color(0xFFDCFCE7);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color warningOrangeBg = Color(0xFFFEF3C7);
  static const Color criticalRed = Color(0xFFE5484D);
  static const Color criticalRedBg = Color(0xFFFEE2E2);

  // Border & Divider
  static const Color borderLight = Color(0xFFE6E4F0);

  // Gradients
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF6B4EFF),
      Color(0xFF4D2BCB),
    ],
  );

  static const LinearGradient softPurpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF8F7FC),
      Color(0xFFEEE9FF),
    ],
  );
}
