/// Snackbars réutilisables Material 3.
///
/// Fournit :
/// - Success
/// - Error
/// - Warning
/// - Info
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Helper pour les snackbars.
class AppSnackbars {
  AppSnackbars._();

  /// Snackbar de succès (vert).
  static void success(
      BuildContext context,
      String message, {
        Duration duration = const Duration(seconds: 3),
      }) {
    _show(
      context,
      message: message,
      icon: Icons.check_circle_outline,
      backgroundColor: AppColors.success,
      duration: duration,
    );
  }

  /// Snackbar d'erreur (rouge).
  static void error(
      BuildContext context,
      String message, {
        Duration duration = const Duration(seconds: 4),
      }) {
    _show(
      context,
      message: message,
      icon: Icons.error_outline,
      backgroundColor: AppColors.error,
      duration: duration,
    );
  }

  /// Snackbar d'avertissement (orange).
  static void warning(
      BuildContext context,
      String message, {
        Duration duration = const Duration(seconds: 3),
      }) {
    _show(
      context,
      message: message,
      icon: Icons.warning_amber_rounded,
      backgroundColor: AppColors.warning,
      duration: duration,
    );
  }

  /// Snackbar d'information (bleu).
  static void info(
      BuildContext context,
      String message, {
        Duration duration = const Duration(seconds: 3),
      }) {
    _show(
      context,
      message: message,
      icon: Icons.info_outline,
      backgroundColor: AppColors.info,
      duration: duration,
    );
  }

  /// Snackbar avec action.
  static void withAction(
      BuildContext context, {
        required String message,
        required String actionLabel,
        required VoidCallback onAction,
        Color? backgroundColor,
        IconData? icon,
        Duration duration = const Duration(seconds: 5),
      }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white),
              const SizedBox(width: 12),
            ],
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: backgroundColor ?? AppColors.primaryGreen,
        behavior: SnackBarBehavior.floating,
        duration: duration,
        action: SnackBarAction(
          label: actionLabel,
          textColor: Colors.white,
          onPressed: onAction,
        ),
      ),
    );
  }

  /// Snackbar interne.
  static void _show(
      BuildContext context, {
        required String message,
        required IconData icon,
        required Color backgroundColor,
        required Duration duration,
      }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        duration: duration,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}