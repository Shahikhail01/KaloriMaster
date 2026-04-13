import 'package:flutter/material.dart';

/// Obsidian Green — premium dark health & wellness design system
class AppColors {
  AppColors._();

  // ── Backgrounds ───────────────────────────────────────────────
  static const Color background     = Color(0xFF070B11); // deepest dark
  static const Color surface        = Color(0xFF0F1520); // card background
  static const Color surfaceVariant = Color(0xFF172130); // slightly lighter
  static const Color surfaceElevated = Color(0xFF1E2A3D); // elevated elements

  // ── Primary — Mint Glow ───────────────────────────────────────
  static const Color primary          = Color(0xFF00E5A3);
  static const Color primaryLight     = Color(0xFF4DFFBE);
  static const Color primaryDark      = Color(0xFF00B081);
  static const Color primaryContainer = Color(0xFF003D2B);
  static const Color onPrimary        = Color(0xFF001A12);

  // ── Secondary — Electric Indigo ───────────────────────────────
  static const Color secondary          = Color(0xFF6366F1);
  static const Color secondaryLight     = Color(0xFF818CF8);
  static const Color secondaryDark      = Color(0xFF4F46E5);
  static const Color secondaryContainer = Color(0xFF1E1B4B);

  // ── Accent – Amber (calories / energy) ───────────────────────
  static const Color accent     = Color(0xFFF59E0B);
  static const Color accentLight = Color(0xFFFBBF24);
  static const Color accentDark  = Color(0xFFD97706);

  // ── Text ──────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFFE8F0F8);
  static const Color textSecondary = Color(0xFF8BA0C0);
  static const Color textHint      = Color(0xFF44566A);
  static const Color textOnPrimary = Color(0xFF001A12);

  // ── Semantic ──────────────────────────────────────────────────
  static const Color error        = Color(0xFFFF4757);
  static const Color errorLight   = Color(0xFFFF8A95);
  static const Color success      = Color(0xFF00E5A3);
  static const Color warning      = Color(0xFFF59E0B);
  static const Color info         = Color(0xFF818CF8);

  // ── Borders ───────────────────────────────────────────────────
  static const Color border      = Color(0xFF1E2C40);
  static const Color borderLight = Color(0xFF2D3F5C);

  // ── Macro colours ─────────────────────────────────────────────
  static const Color proteinColor = Color(0xFFFF6B9D); // rose-pink
  static const Color carbsColor   = Color(0xFF00E5A3); // mint
  static const Color fatColor     = Color(0xFFF59E0B); // amber

  // ── Calorie level colours ─────────────────────────────────────
  static const Color caloriesLow    = Color(0xFF00E5A3);
  static const Color caloriesMedium = Color(0xFFF59E0B);
  static const Color caloriesHigh   = Color(0xFFFF4757);

  // ── Gradient presets ──────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00E5A3), Color(0xFF00B8D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient brandGradient = LinearGradient(
    colors: [Color(0xFF00E5A3), Color(0xFF6366F1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF0F1520), Color(0xFF172130)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF070B11), Color(0xFF0D1A26)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ── Glow helpers ──────────────────────────────────────────────
  static List<BoxShadow> primaryGlow({double radius = 24, double opacity = 0.25}) => [
    BoxShadow(color: primary.withValues(alpha: opacity), blurRadius: radius, spreadRadius: 0),
  ];

  static List<BoxShadow> cardShadow = [
    BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 16, offset: const Offset(0, 4)),
  ];
}
