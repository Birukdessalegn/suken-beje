import 'package:flutter/material.dart';

/// Centralized brand palette for Suken Beje (ሱቄን በእጄ):
/// Royal Purple, Champagne Gold, and Clean White.
abstract final class AppColors {
  // Primary & Accent Brand Colors
  static const Color primaryPurple = Color(0xFF402078); // Royal Purple
  static const Color champagneGold = Color(0xFFD5AD55); // Champagne Gold
  static const Color secondaryPurple = Color(0xFF5A379B);
  static const Color primaryPurpleDark = Color(0xFF2D1458);
  static const Color primaryPurpleLight = Color(0xFF6B4BA3);

  // Surface & Background Colors
  static const Color backgroundWhite = Color(0xFFFFFFFF); // Pure White
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color surfaceLightPurple = Color(0xFFEDE6F5); // Soft Purple
  static const Color surfaceSubtlePurple = Color(0xFFE3D8F0);
  static const Color surfaceChampagne = Color(0xFFFBF5E6);

  // Text Colors
  static const Color textDarkNavy = Color(0xFF251D30); // Primary Text
  static const Color textSecondary = Color(0xFF777180); // Secondary Text
  static const Color textMuted = Color(0xFF9C96A4);

  // Semantic / Status Colors
  static const Color positiveGreen = Color(0xFF16845B); // Success
  static const Color positiveGreenBg = Color(0xFFE3F5EE);
  static const Color warningOrange = Color(0xFFD99524); // Warning
  static const Color warningOrangeBg = Color(0xFFFEF4E2);
  static const Color criticalRed = Color(0xFFD94B4B); // Error
  static const Color criticalRedBg = Color(0xFFFDECEC);

  // Subtle Cool Border & Divider
  static const Color borderLight = Color(0xFFECEAF2);

  // Refined Brand Gradient (used sparingly for Splash & primary emblem)
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF402078),
      Color(0xFF2D1458),
    ],
  );
}
