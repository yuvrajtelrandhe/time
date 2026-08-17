import 'package:flutter/material.dart';

/// Central color palette for TimeFlow.
/// Neon purple / pink / blue on a deep dark canvas — the Gen-Z aesthetic.
class AppColors {
  AppColors._();

  // Backgrounds
  static const Color bgPrimary = Color(0xFF060615);
  static const Color bgSecondary = Color(0xFF0D0E21);
  static const Color surface = Color(0xFF13142B);
  static const Color surfaceElevated = Color(0xFF1A1B36);

  // Neon accents
  static const Color neonPurple = Color(0xFF7C4DFF);
  static const Color neonBlue = Color(0xFF448AFF);
  static const Color neonPink = Color(0xFFFF4D8D);
  static const Color neonOrange = Color(0xFFFF7A45);
  static const Color neonGreen = Color(0xFF00E5A0);
  static const Color neonRed = Color(0xFFFF5C6C);

  // Text
  static const Color textPrimary = Color(0xFFF5F5FF);
  static const Color textSecondary = Color(0xFFA0A3C4);
  static const Color textMuted = Color(0xFF6C6F94);

  // Gradients
  static const LinearGradient timerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [neonPurple, neonBlue],
  );

  static const LinearGradient stopwatchGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [neonPink, neonOrange],
  );

  static const LinearGradient brandGradient = LinearGradient(
    colors: [neonPurple, neonPink, neonBlue],
  );

  static const Gradient dialGradient = SweepGradient(
    colors: [neonPurple, neonBlue, neonPink, neonPurple],
  );

  static LinearGradient softCardGradient({Color? tint}) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          (tint ?? neonPurple).withValues(alpha: 0.18),
          surface,
        ],
      );
}
