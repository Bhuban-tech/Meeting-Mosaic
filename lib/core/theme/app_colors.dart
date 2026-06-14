import 'package:flutter/material.dart';

/// Centralized color palette for Meeting Mosaic.
/// Keep all raw color values here so the rest of the app
/// never hardcodes hex values directly.
class AppColors {
  AppColors._();

  // Brand / attention colors
  static const Color focused = Color(0xFF2ECC71); // Emerald Green
  static const Color distracted = Color(0xFFF1C40F); // Amber / Yellow
  static const Color lost = Color(0xFFE74C3C); // Coral Red

  // Gradient endpoints (green -> blue)
  static const Color gradientStart = Color(0xFF2ECC71);
  static const Color gradientEnd = Color(0xFF3498DB);

  // Neutrals
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF2C3E50);
  static const Color textSecondary = Color(0xFF8C9CAF);
  static const Color divider = Color(0xFFEDF1F5);

  // Glass overlay
  static const Color glassOverlay = Color(0x99FFFFFF);
  static const Color scrimDark = Color(0x66000000);

  /// Primary gradient used on hero buttons / headers.
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gradientStart, gradientEnd],
  );

  /// Soft background gradient for the active meeting screen.
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFE8F8F0), Color(0xFFE3F2FD)],
  );

  /// Returns the semantic color for an attention score (0-100).
  static Color forAttentionScore(double score) {
    if (score >= 70) return focused;
    if (score >= 40) return distracted;
    return lost;
  }
}
