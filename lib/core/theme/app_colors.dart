import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color background = Color(0xFF050505);
  static const Color surface = Color(0xFF121212);
  static const Color card = Color(0xFF161616);
  static const Color border = Color(0xFF272727);

  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFF9E9E9E);
  static const Color textTertiary = Color(0xFF6E6E6E);

  static const Color accent = Color(0xFF8B7CF6);
  static const Color accentSoft = Color(0xFFB3A6FF);
  static const Color gradientStart = Color(0xFF6D5BD0);
  static const Color gradientEnd = Color(0xFF9F8FFF);

  static const Color danger = Color(0xFFFF6B6B);

  /// Fake Store product photos ship on white backgrounds; this is the panel
  /// they sit in on the dark theme.
  static const Color imageWell = Color(0xFFF7F7F7);

  static const Color shimmerBase = Color(0xFF222222);
  static const Color shimmerHighlight = Color(0xFF383838);
}
