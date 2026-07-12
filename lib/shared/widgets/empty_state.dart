/// Widget d'état vide avec illustration et message.
///
/// Utilisé pour :
/// - Listes vides
/// - Recherche sans résultat
/// - Aucun animal, aucun RDV, etc.
library;

import 'package:flutter/material.dart';

/// État vide réutilisable.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double iconSize;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.actionLabel,
    this.onAction,
    this.iconSize = 64,
  });

  /// Liste vide (générique).
  factory EmptyState.list({
    Key? key,
    String? title,
    String? description,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return EmptyState(
      key: key,
      icon: Icons.inbox_outlined,
      title: title ?? 'Aucun élément',
      description: description ?? 'La liste est vide pour le moment.',
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Recherche sans résultat.
  factory EmptyState.search({
    Key? key,
    String? query,
  }) {
    return EmptyState(
      key: key,
      icon: Icons.search_off,
      title: 'Aucun résultat',
      description: query != null
          ? 'Aucun résultat pour "$query"'
          : 'Essayez avec d\'autres termes de recherche.',
    );
  }

  /// Aucun animal.
  factory EmptyState.animals({
    Key? key,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return EmptyState(
      key: key,
      icon: Icons.pets,
      title: 'Aucun animal',
      description: 'Ajoutez votre premier animal pour commencer.',
      actionLabel: actionLabel ?? 'Ajouter un animal',
      onAction: onAction,
    );
  }

  /// Aucun rendez-vous.
  factory EmptyState.appointments({
    Key? key,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return EmptyState(
      key: key,
      icon: Icons.event_available,
      title: 'Aucun rendez-vous',
      description: 'Vous n\'avez aucun rendez-vous à venir.',
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Aucune notification.
  factory EmptyState.notifications({Key? key}) {
    return const EmptyState(
      icon: Icons.notifications_none,
      title: 'Aucune notification',
      description: 'Vous êtes à jour !',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: iconSize * 1.8,
              height: iconSize * 1.8,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: iconSize,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            if (description != null) ...[
              const SizedBox(height: 8),
              Text(
                description!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}