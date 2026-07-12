/// Dialogues réutilisables Material 3.
///
/// Fournit :
/// - Confirmation
/// - Information
/// - Alerte
/// - Saisie
library;

import 'package:flutter/material.dart';

/// Helper pour les dialogues.
class AppDialogs {
  AppDialogs._();

  /// Dialogue de confirmation.
  static Future<bool> confirm({
    required BuildContext context,
    required String title,
    required String message,
    String confirmLabel = 'Confirmer',
    String cancelLabel = 'Annuler',
    bool isDestructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: isDestructive
                ? FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            )
                : null,
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Dialogue d'information.
  static Future<void> info({
    required BuildContext context,
    required String title,
    required String message,
    String okLabel = 'OK',
  }) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(okLabel),
          ),
        ],
      ),
    );
  }

  /// Dialogue d'alerte.
  static Future<void> alert({
    required BuildContext context,
    required String title,
    required String message,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          Icons.warning_amber_rounded,
          color: Theme.of(context).colorScheme.error,
          size: 48,
        ),
        title: Text(title),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Dialogue de saisie (ex: motif d'annulation).
  static Future<String?> input({
    required BuildContext context,
    required String title,
    required String label,
    String? hint,
    String? confirmLabel,
    int maxLines = 1,
    bool required = true,
  }) async {
    final controller = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              if (required && text.isEmpty) return;
              Navigator.pop(context, text);
            },
            child: Text(confirmLabel ?? 'Valider'),
          ),
        ],
      ),
    );

    controller.dispose();
    return result;
  }

  /// Bottom sheet d'action.
  static Future<T?> showActions<T>({
    required BuildContext context,
    required String title,
    required List<BottomSheetAction> actions,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const Divider(height: 1),
            ...actions.map(
                  (action) => ListTile(
                leading: Icon(action.icon, color: action.color),
                title: Text(
                  action.label,
                  style: TextStyle(color: action.color),
                ),
                onTap: () => Navigator.pop(context, action.value as T?),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// Action pour bottom sheet.
class BottomSheetAction {
  final IconData icon;
  final String label;
  final Color? color;
  final dynamic value;

  const BottomSheetAction({
    required this.icon,
    required this.label,
    this.color,
    this.value,
  });
}