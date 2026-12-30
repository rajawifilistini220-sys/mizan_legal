import 'package:flutter/material.dart';

/// Formal, calm legal color palette for both Light and Dark themes.
abstract final class AppColors {
  // Brand Core
  static const Color navy = Color(0xFF1E293B); // Deep Navy Blue (primary)
  static const Color navyDark = Color(0xFF0F172A); // Deepest Slate Navy
  static const Color navyLight = Color(0xFF334155); // Muted Slate Navy
  static const Color gold = Color(0xFFD97706); // Warm Amber/Gold (accent)
  static const Color goldLight = Color(0xFFF59E0B); // Brighter Gold for dark mode
  static const Color goldSoftLight = Color(0xFFFEF3C7); // Soft Amber tint
  static const Color goldSoftDark = Color(0xFF3B280A); // Dark Amber tint

  // Light Mode Neutrals
  static const Color lightBackground = Color(0xFFF8FAFC); // Soft Slate 50
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF1F5F9); // Slate 100
  static const Color lightBorder = Color(0xFFE2E8F0); // Slate 200
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF64748B);

  // Dark Mode Neutrals
  static const Color darkBackground = Color(0xFF0B1120); // Midnight Slate
  static const Color darkSurface = Color(0xFF131C2E); // Elevated Navy Card
  static const Color darkSurfaceAlt = Color(0xFF1E293B); // Slate 800
  static const Color darkBorder = Color(0xFF283548);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextMuted = Color(0xFF94A3B8);

  // Semantic Case Statuses
  static const Color statusOngoing = Color(0xFF0D9488); // Calm Teal (جارية)
  static const Color statusOngoingBgLight = Color(0xFFCCFBF1);
  static const Color statusOngoingBgDark = Color(0xFF134E4A);

  static const Color statusPostponed = Color(0xFFD97706); // Amber (مؤجلة)
  static const Color statusPostponedBgLight = Color(0xFFFEF3C7);
  static const Color statusPostponedBgDark = Color(0xFF451A03);

  static const Color statusRuled = Color(0xFF4F46E5); // Dignified Indigo (محكومة)
  static const Color statusRuledBgLight = Color(0xFFE0E7FF);
  static const Color statusRuledBgDark = Color(0xFF1E1B4B);

  static const Color danger = Color(0xFFDC2626);
  static const Color dangerDark = Color(0xFFF87171);
  static const Color success = Color(0xFF059669);
}
