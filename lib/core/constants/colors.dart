import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors (2027 Commercial Fintech Palette)
  static const Color midnightNavy = Color(0xFF0B1324);
  static const Color primaryNavy = Color(0xFF14233B);
  static const Color primaryTeal = Color(0xFF0D9488);
  static const Color primaryTealLight = Color(0xFF2DD4BF);
  static const Color primaryTealDark = Color(0xFF0F766E);
  static const Color accentIndigo = Color(0xFF4F46E5);
  static const Color accentViolet = Color(0xFF7C3AED);
  static const Color accentVioletLight = Color(0xFFA78BFA);

  // Semantic Colors
  static const Color success = Color(0xFF059669);
  static const Color successLight = Color(0xFF34D399);
  static const Color warning = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFE11D48);
  static const Color dangerLight = Color(0xFFFB7185);
  static const Color info = Color(0xFF0284C7);
  static const Color infoLight = Color(0xFF38BDF8);

  // Neutral Colors — Crisp Layered Light Surfaces
  static const Color transparent = Colors.transparent;
  static const Color white = Color(0xFFFFFFFF);
  static const Color backgroundLight = Color(0xFFF7F9FC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceWellLight = Color(0xFFEFF3F8);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color dividerLight = Color(0xFFEDF2F7);

  // Neutral Colors — Deep Midnight Layered Dark Surfaces
  static const Color backgroundDark = Color(0xFF070C17);
  static const Color surfaceDark = Color(0xFF0F172A);
  static const Color surfaceElevatedDark = Color(0xFF162033);
  static const Color surfaceWellDark = Color(0xFF0B1221);
  static const Color borderDark = Color(0xFF1E293B);
  static const Color dividerDark = Color(0xFF1A2438);

  // Text Colors (Light Theme)
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textTertiaryLight = Color(0xFF94A3B8);
  static const Color textOnPrimaryLight = Color(0xFFFFFFFF);
  static const Color textOnSurfaceLight = Color(0xFF0F172A);

  // Text Colors (Dark Theme)
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textTertiaryDark = Color(0xFF64748B);
  static const Color textOnPrimaryDark = Color(0xFF070C17);
  static const Color textOnSurfaceDark = Color(0xFFF8FAFC);

  // Chart Colors (Restrained Fintech Palette)
  static const List<Color> chartColors = [
    Color(0xFF0D9488), // Precision Teal
    Color(0xFF4F46E5), // Deep Indigo
    Color(0xFFD97706), // Warm Amber
    Color(0xFF059669), // Emerald
    Color(0xFF0284C7), // Ocean Sky
    Color(0xFF7C3AED), // Violet
    Color(0xFFE11D48), // Crimson Rose
    Color(0xFF64748B), // Cool Slate
  ];

  // Subtle Executive Hero Gradients (Restrained)
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF0B1324), Color(0xFF14233B), Color(0xFF113540)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient successGradient = LinearGradient(
    colors: [success, successLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient warningGradient = LinearGradient(
    colors: [warning, warningLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient dangerGradient = LinearGradient(
    colors: [danger, dangerLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Status Colors
  static const Color statusActive = success;
  static const Color statusInactive = textTertiaryLight;
  static const Color statusPending = warning;
  static const Color statusFailed = danger;
  static const Color statusDraft = textTertiaryLight;
  static const Color statusPublished = success;
  static const Color statusArchived = textTertiaryLight;
}

extension ColorExtension on Color {
  Color withOpacityValue(final double opacity) => withValues(alpha: opacity);
}