import 'package:flutter/material.dart';

class AppColors {
  // Sikka Warm Cream & Golden Amber Palette
  // Primary brand accent: Warm Honey Golden Amber
  static const Color primary = Color(0xFFE59438); // Golden Amber / Honey Orange
  static const Color primaryDark = Color(0xFFC77B26);
  static const Color primaryLight = Color(0xFFF3B066);

  // Matte Black for active pills and hero recommendation cards
  static const Color darkPill = Color(0xFF181A1D);
  static const Color darkPillText = Color(0xFFFFFFFF);

  // Floating Action Button Golden Glow
  static const Color fabColor = Color(0xFFE59438);
  static const Color fabShadow = Color(0x55E59438);

  // Neutral colors - Light Mode (Warm Alabaster / Ivory / Cream)
  static const Color lightBackground = Color(0xFFF6F3EE); // Warm sand / cream background
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFEBE7DF);
  static const Color lightChip = Color(0xFFEDE9E1);
  static const Color lightTextPrimary = Color(0xFF14171A);
  static const Color lightTextSecondary = Color(0xFF888A8F);
  static const Color lightDivider = Color(0xFFF0ECE4);

  // Neutral colors - Dark Mode (Warm Charcoal)
  static const Color darkBackground = Color(0xFF141517);
  static const Color darkSurface = Color(0xFF1B1C1F);
  static const Color darkCard = Color(0xFF1F2024);
  static const Color darkBorder = Color(0xFF2C2D33);
  static const Color darkChip = Color(0xFF28292E);
  static const Color darkTextPrimary = Color(0xFFF6F4F0);
  static const Color darkTextSecondary = Color(0xFF9E9FA5);
  static const Color darkDivider = Color(0xFF25262B);

  // Status & Category colors
  static const Color statusActive = Color(0xFF10B981); // Emerald Green
  static const Color statusExpiring = Color(0xFFE59438); // Amber
  static const Color statusExpired = Color(0xFFEF4444); // Red
  static const Color statusPending = Color(0xFF3B82F6); // Blue
  static const Color statusCompleted = Color(0xFF10B981);

  // Donut chart category colors matching reference
  static const Color chartHousing = Color(0xFFE59438); // Amber
  static const Color chartDining = Color(0xFFE05638); // Rust orange
  static const Color chartShopping = Color(0xFF06B6D4); // Cyan
  static const Color chartGroceries = Color(0xFF10B981); // Emerald
  static const Color chartOther = Color(0xFF9CA3AF); // Gray

  // Aliases for convenience
  static const Color success = statusActive;
  static const Color warning = statusExpiring;
  static const Color border = lightBorder;
  static const Color textPrimary = lightTextPrimary;
  static const Color textSecondary = lightTextSecondary;
  static const Color secondary = darkPill;
  static const Color spotlightCard = darkPill;
  static const Color oliveLight = Color(0xFFEFF5E6);
  static const Color oliveButton = Color(0xFF5E8B3A);
  static const Color goldAccent = primary;
  static const Color chartPurple = Color(0xFF8B5CF6);
  static const Color chartGreen = statusActive;
  static const Color chartTeal = Color(0xFF0D9488);
  static const Color chartAmber = primary;
  static const Color chartCoral = chartDining;
}
