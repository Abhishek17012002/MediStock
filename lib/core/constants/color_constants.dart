import 'package:flutter/material.dart';

/// Medical theme color palette for MediStock
class AppColors {
  AppColors._();

  // ─── Primary (Medical Blue) ───
  static const Color primary = Color(0xFF1565C0);
  static const Color primaryLight = Color(0xFF42A5F5);
  static const Color primaryDark = Color(0xFF0D47A1);
  static const Color primarySurface = Color(0xFFE3F2FD);

  // ─── Secondary (Health Green) ───
  static const Color secondary = Color(0xFF2E7D32);
  static const Color secondaryLight = Color(0xFF66BB6A);
  static const Color secondaryDark = Color(0xFF1B5E20);
  static const Color secondarySurface = Color(0xFFE8F5E9);

  // ─── Accent (Warm Amber) ───
  static const Color accent = Color(0xFFF57C00);
  static const Color accentLight = Color(0xFFFFB74D);
  static const Color accentSurface = Color(0xFFFFF3E0);

  // ─── Surfaces & Backgrounds ───
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF0F2F5);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // ─── Text Colors ───
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFF9CA3AF);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFFFFFFFF);

  // ─── Status Colors ───
  static const Color success = Color(0xFF2E7D32);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warning = Color(0xFFF57C00);
  static const Color warningLight = Color(0xFFFFF3E0);
  static const Color error = Color(0xFFD32F2F);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color info = Color(0xFF1976D2);
  static const Color infoLight = Color(0xFFE3F2FD);

  // ─── Stock Status ───
  static const Color stockGood = Color(0xFF2E7D32);
  static const Color stockLow = Color(0xFFF57C00);
  static const Color stockCritical = Color(0xFFD32F2F);
  static const Color stockOut = Color(0xFF9E9E9E);

  // ─── Expiry Status ───
  static const Color expiryValid = Color(0xFF2E7D32);
  static const Color expirySoon = Color(0xFFF57C00);
  static const Color expiryExpired = Color(0xFFD32F2F);

  // ─── Payment method colors ───
  static const Color cashColor = Color(0xFF2E7D32);
  static const Color upiColor = Color(0xFF6A1B9A);
  static const Color cardColor = Color(0xFF1565C0);

  // ─── Divider & Border ───
  static const Color divider = Color(0xFFE5E7EB);
  static const Color border = Color(0xFFD1D5DB);

  // ─── Shimmer ───
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);

  // ─── Dark Theme ───
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkSurfaceVariant = Color(0xFF334155);
  static const Color darkCardBackground = Color(0xFF1E293B);
  static const Color darkTextPrimary = Color(0xFFE2E8F0);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkDivider = Color(0xFF334155);
  static const Color darkBorder = Color(0xFF475569);

  // ─── Gradient Presets ───
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, accentLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient dashboardGradient = LinearGradient(
    colors: [Color(0xFF1565C0), Color(0xFF1976D2), Color(0xFF42A5F5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
