import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // --- Vert principal ---
  static const Color primary = Color(0xFF2E7D32);
  static const Color primaryLight = Color(0xFF60AD5E);
  static const Color primaryDark = Color(0xFF005005);
  static const Color primaryContainer = Color(0xFFC8E6C9);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFF002106);

  // --- Secondaire (vert menthe) ---
  static const Color secondary = Color(0xFF4CAF50);
  static const Color secondaryLight = Color(0xFF80E083);
  static const Color secondaryDark = Color(0xFF1B5E20);
  static const Color secondaryContainer = Color(0xFFA5D6A7);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color onSecondaryContainer = Color(0xFF002106);

  // --- Surface ---
  static const Color surface = Color(0xFFFFFBFF);
  static const Color surfaceDim = Color(0xFFDAD8DB);
  static const Color surfaceBright = Color(0xFFFFFBFF);
  static const Color surfaceContainer = Color(0xFFF4F1F5);
  static const Color surfaceContainerLow = Color(0xFFEEECEF);
  static const Color surfaceContainerHigh = Color(0xFFEAE6EA);
  static const Color onSurface = Color(0xFF1C1B1F);
  static const Color onSurfaceVariant = Color(0xFF49454F);

  // --- Error ---
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color onErrorContainer = Color(0xFF410002);

  // --- Success / Warning / Info ---
  static const Color success = Color(0xFF2E7D32);
  static const Color successContainer = Color(0xFFC8E6C9);
  static const Color warning = Color(0xFFF57F17);
  static const Color warningContainer = Color(0xFFFFE082);
  static const Color info = Color(0xFF1565C0);
  static const Color infoContainer = Color(0xFFBBDEFB);

  // --- Outline / Border ---
  static const Color outline = Color(0xFF7A757F);
  static const Color outlineVariant = Color(0xFFCBC4CF);

  // --- Background ---
  static const Color background = Color(0xFFFFFBFF);
  static const Color onBackground = Color(0xFF1C1B1F);

  // --- Texte ---
  static const Color textPrimary = Color(0xFF1C1B1F);
  static const Color textSecondary = Color(0xFF49454F);
  static const Color textHint = Color(0xFF7A757F);

  // --- Statuts ---
  static const Color statusActive = Color(0xFF2E7D32);
  static const Color statusPending = Color(0xFFF57F17);
  static const Color statusSuspended = Color(0xFFBA1A1A);
  static const Color statusCompleted = Color(0xFF1565C0);
  static const Color statusCanceled = Color(0xFF757575);
  static const Color statusUrgent = Color(0xFFD32F2F);
  static const Color statusInProgress = Color(0xFF6A1B9A);

  // --- Chirurgie ---
  static const Color surgery = Color(0xFFAD1457);
  static const Color vaccination = Color(0xFF00695C);
  static const Color emergency = Color(0xFFBF360C);
  static const Color followUp = Color(0xFF4527A0);
  static const Color grooming = Color(0xFF00838F);
  static const Color radiology = Color(0xFF283593);
  static const Color analysis = Color(0xFF4E342E);

  // --- Gradients ---
  static const LinearGradient primaryGradient =
      LinearGradient(colors: [primary, primaryLight], begin: Alignment.topLeft, end: Alignment.bottomRight);
}
