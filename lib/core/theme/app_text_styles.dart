import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Styles de texte de l'application (police Poppins via Google Fonts).
///
/// Tous les styles sont exposés en tant que getters statiques renvoyant
/// un [TextStyle], ce qui permet d'utiliser `.copyWith(...)` partout.
class AppTextStyles {
  AppTextStyles._();

  static TextStyle _poppins({
    required double size,
    FontWeight weight = FontWeight.w400,
    double height = 1.5,
    double? letterSpacing,
  }) =>
      GoogleFonts.poppins(
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacing,
      );

  // ── Headline ──────────────────────────────────────────────────────────────
  static TextStyle get headlineLarge =>
      _poppins(size: 32, weight: FontWeight.w700, height: 1.25);
  static TextStyle get headlineMedium =>
      _poppins(size: 26, weight: FontWeight.w600, height: 1.3);
  static TextStyle get headlineSmall =>
      _poppins(size: 22, weight: FontWeight.w600, height: 1.35);

  // ── Title ────────────────────────────────────────────────────────────────
  static TextStyle get titleLarge =>
      _poppins(size: 20, weight: FontWeight.w600, height: 1.4);
  static TextStyle get titleMedium =>
      _poppins(size: 17, weight: FontWeight.w500, height: 1.45);
  static TextStyle get titleSmall =>
      _poppins(size: 15, weight: FontWeight.w500, height: 1.45);

  // ── Label ────────────────────────────────────────────────────────────────
  static TextStyle get labelLarge =>
      _poppins(size: 14, weight: FontWeight.w600, height: 1.5, letterSpacing: 0.1);
  static TextStyle get labelMedium =>
      _poppins(size: 12, weight: FontWeight.w500, height: 1.5, letterSpacing: 0.5);
  static TextStyle get labelSmall =>
      _poppins(size: 11, weight: FontWeight.w500, height: 1.5, letterSpacing: 0.5);

  // ── Body ──────────────────────────────────────────────────────────────────
  static TextStyle get bodyLarge =>
      _poppins(size: 16, weight: FontWeight.w400, height: 1.5);
  static TextStyle get bodyMedium =>
      _poppins(size: 14, weight: FontWeight.w400, height: 1.5);
  static TextStyle get bodySmall =>
      _poppins(size: 12, weight: FontWeight.w400, height: 1.5);
}
