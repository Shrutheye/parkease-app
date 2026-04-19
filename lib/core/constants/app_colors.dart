import 'package:flutter/material.dart';

/// ParkEase curated color palette.
/// Dark-mode first design with vibrant accent colors.
class AppColors {
  AppColors._();

  // ── Primary Brand Colors ──
  static const Color primary = Color(0xFF6C5CE7);
  static const Color primaryLight = Color(0xFF8B7CF6);
  static const Color primaryDark = Color(0xFF5A4BD1);

  // ── Accent / Secondary ──
  static const Color accent = Color(0xFF00D2FF);
  static const Color accentLight = Color(0xFF5BE0FF);
  static const Color accentDark = Color(0xFF00A8CC);

  // ── Surface & Background (Dark Mode) ──
  static const Color background = Color(0xFF0A0E21);
  static const Color surface = Color(0xFF1D1F33);
  static const Color surfaceLight = Color(0xFF282A45);
  static const Color surfaceElevated = Color(0xFF2D2F4A);
  static const Color card = Color(0xFF1D1F33);

  // ── Text Colors ──
  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFFB0B3C5);
  static const Color textTertiary = Color(0xFF6C6F85);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ── Status Colors ──
  static const Color success = Color(0xFF00C853);
  static const Color successLight = Color(0xFF69F0AE);
  static const Color warning = Color(0xFFFFAB00);
  static const Color warningLight = Color(0xFFFFD54F);
  static const Color error = Color(0xFFFF5252);
  static const Color errorLight = Color(0xFFFF8A80);
  static const Color info = Color(0xFF448AFF);

  // ── Booking Status Colors ──
  static const Color statusPending = Color(0xFFFFAB00);
  static const Color statusConfirmed = Color(0xFF448AFF);
  static const Color statusActive = Color(0xFF00C853);
  static const Color statusCompleted = Color(0xFF6C5CE7);
  static const Color statusCancelled = Color(0xFFFF5252);

  // ── Spot Availability ──
  static const Color available = Color(0xFF00C853);
  static const Color occupied = Color(0xFFFF5252);
  static const Color maintenance = Color(0xFFFFAB00);

  // ── Gradient Presets ──
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [surface, surfaceLight],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1D1F33), Color(0xFF282A45)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Shimmer Colors ──
  static const Color shimmerBase = Color(0xFF1D1F33);
  static const Color shimmerHighlight = Color(0xFF2D2F4A);

  // ── Divider & Border ──
  static const Color divider = Color(0xFF2D2F4A);
  static const Color border = Color(0xFF3D3F5A);
  static const Color borderLight = Color(0xFF4D4F6A);

  // ── Shadow ──
  static const Color shadow = Color(0x406C5CE7);
  static const Color shadowDark = Color(0x80000000);

  // ── Overlay ──
  static const Color overlay = Color(0x80000000);
  static const Color overlayLight = Color(0x40000000);
}
