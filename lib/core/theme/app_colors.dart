import 'package:flutter/material.dart';

/// Palette de couleurs de l'application VetCompagnon.
///
/// Thème vert vétérinaire avec accents orangés pour les CTA.
/// Supporte les modes clair et sombre.
class AppColors {
  AppColors._();

  // =========================================================================
  // Couleurs primaires — Thème vert vétérinaire
  // =========================================================================

  /// Vert principal (primaire).
  static const Color primaryGreen = Color(0xFF2E7D5B);

  /// Vert foncé (primaire variant).
  static const Color primaryGreenDark = Color(0xFF1B5E40);

  /// Vert clair (primaire light).
  static const Color primaryGreenLight = Color(0xFFA5D6B7);

  /// Vert très clair (surface tint).
  static const Color primaryGreenSurface = Color(0xFFE8F5E9);

  // =========================================================================
  // Couleurs d'accent
  // =========================================================================

  /// Orange chaud pour les CTA.
  static const Color accentOrange = Color(0xFFFF8C42);

  /// Orange foncé.
  static const Color accentOrangeDark = Color(0xFFE67A30);

  /// Orange clair.
  static const Color accentOrangeLight = Color(0xFFFFCCBC);

  // =========================================================================
  // Couleurs sémantiques
  // =========================================================================

  /// Couleur de succès.
  static const Color success = Color(0xFF4CAF50);

  /// Couleur d'erreur.
  static const Color error = Color(0xFFE53935);

  /// Couleur d'avertissement.
  static const Color warning = Color(0xFFFFA726);

  /// Couleur d'information.
  static const Color info = Color(0xFF29B6F6);

  // =========================================================================
  // Couleurs neutres — Mode clair
  // =========================================================================

  /// Fond principal (mode clair).
  static const Color backgroundLight = Color(0xFFF8FAF8);

  /// Surface (mode clair).
  static const Color surfaceLight = Color(0xFFFFFFFF);

  /// Surface variant (mode clair).
  static const Color surfaceVariantLight = Color(0xFFF1F5F2);

  /// Texte principal (mode clair).
  static const Color onBackgroundLight = Color(0xFF1A1A1A);

  /// Texte secondaire (mode clair).
  static const Color onSurfaceLight = Color(0xFF424242);

  /// Texte tertiaire (mode clair).
  static const Color onSurfaceVariantLight = Color(0xFF757575);

  /// Bordure (mode clair).
  static const Color outlineLight = Color(0xFFE0E0E0);

  /// Bordure variant (mode clair).
  static const Color outlineVariantLight = Color(0xFFEEEEEE);

  // =========================================================================
  // Couleurs neutres — Mode sombre
  // =========================================================================

  /// Fond principal (mode sombre).
  static const Color backgroundDark = Color(0xFF0F1A14);

  /// Surface (mode sombre).
  static const Color surfaceDark = Color(0xFF1A2B22);

  /// Surface variant (mode sombre).
  static const Color surfaceVariantDark = Color(0xFF243529);

  /// Texte principal (mode sombre).
  static const Color onBackgroundDark = Color(0xFFE8F5E9);

  /// Texte secondaire (mode sombre).
  static const Color onSurfaceDark = Color(0xFFC8E6C9);

  /// Texte tertiaire (mode sombre).
  static const Color onSurfaceVariantDark = Color(0xFFA5D6B7);

  /// Bordure (mode sombre).
  static const Color outlineDark = Color(0xFF37474F);

  /// Bordure variant (mode sombre).
  static const Color outlineVariantDark = Color(0xFF2E3D34);

  // =========================================================================
  // Couleurs spécifiques au domaine vétérinaire
  // =========================================================================

  /// Couleur pour les statuts urgents.
  static const Color urgent = Color(0xFFE53935);

  /// Couleur pour les statuts normaux.
  static const Color normal = Color(0xFF4CAF50);

  /// Couleur pour les animaux (espèce canine).
  static const Color dog = Color(0xFF8D6E63);

  /// Couleur pour les animaux (espèce féline).
  static const Color cat = Color(0xFFFFB74D);

  /// Couleur pour les hospitalisations.
  static const Color hospitalization = Color(0xFF7E57C2);

  /// Couleur pour la comptabilité.
  static const Color accounting = Color(0xFF26A69A);

  /// Couleur pour l'inventaire.
  static const Color inventory = Color(0xFF5C6BC0);
}