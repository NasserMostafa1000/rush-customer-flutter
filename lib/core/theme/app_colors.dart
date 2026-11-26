import 'package:flutter/material.dart';

/// Central color tokens for light and dark themes.
///
/// Brand colors are sampled from the Rush Figma file (customer app):
/// the primary CTA is an olive green (`#6B9608`) on white surfaces with
/// soft green skyline / wave backdrops.
abstract final class AppColors {
  // ── Brand ────────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF6B9608);
  static const Color primaryDark = Color(0xFF4F7005);
  static const Color primaryDeep = Color(0xFF245501);
  static const Color primaryLight = Color(0xFF84CC16);
  static const Color primarySoft = Color(0xFFF1F6E3);
  static const Color primaryTint = Color(0xFFE2EDC4);

  /// Warm accent used sparingly (ratings, rush badge, warnings).
  static const Color secondary = Color(0xFFF59E0B);
  static const Color secondaryDark = Color(0xFFB45309);

  // ── Neutrals ─────────────────────────────────────────────────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF0A0A0A);
  static const Color grey50 = Color(0xFFFAFAFA);
  static const Color grey100 = Color(0xFFF4F4F5);
  static const Color grey200 = Color(0xFFE4E4E7);
  static const Color grey300 = Color(0xFFD4D4D8);
  static const Color grey400 = Color(0xFFA1A1AA);
  static const Color grey500 = Color(0xFF71717A);
  static const Color grey600 = Color(0xFF52525B);
  static const Color grey700 = Color(0xFF3F3F46);
  static const Color grey800 = Color(0xFF27272A);
  static const Color grey900 = Color(0xFF18181B);

  // ── Semantic ─────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFEAB308);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);

  // ── Light surfaces ───────────────────────────────────────────────────────
  static const Color lightBackground = Color(0xFFFAFBF7);
  static const Color lightSurface = white;
  static const Color lightOnBackground = grey900;
  static const Color lightOnSurface = grey800;

  // ── Dark surfaces ────────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0E120A);
  static const Color darkSurface = Color(0xFF161B10);
  static const Color darkOnBackground = grey50;
  static const Color darkOnSurface = grey200;

  // ── Gradients ────────────────────────────────────────────────────────────
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryLight, primary, primaryDark],
  );

  static const LinearGradient backdropGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [white, Color(0xFFF1F7E1), Color(0xFFDDEBB5)],
  );
}
