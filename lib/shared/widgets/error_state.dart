/// Widget d'état d'erreur avec bouton retry.
///
/// Utilisé pour :
/// - Erreurs réseau
/// - Erreurs serveur
/// - Timeout
library;

import 'package:flutter/material.dart';

/// État d'erreur réutilisable.
class ErrorState extends StatelessWidget {
  final String title;
  final String? description;
  final VoidCallback? onRetry;
  final IconData icon;

  const ErrorState({
    super.key,
    required this.title,
    this.description,
    this.onRetry,
    this.icon = Icons.error_outline,
  });

  /// Erreur réseau.
  factory ErrorState.network({Key? key, VoidCallback? onRetry}) {
    return ErrorState(
      key: key,
      icon: Icons.wifi_off,
      title: 'Problème de connexion',
      description:
      'Vérifiez votre connexion internet et réessayez.',
      onRetry: onRetry,
    );
  }

  /// Erreur serveur.
  factory ErrorState.server({
    Key? key,
    String? message,
    VoidCallback? onRetry,
  }) {
    return ErrorState(
      key: key,
      icon: Icons.cloud_off,
      title: 'Erreur serveur',
      description: message ?? 'Une erreur est survenue. Veuillez réessayer.',
      onRetry: onRetry,
    );
  }

  /// Timeout.
  factory ErrorState.timeout({Key? key, VoidCallback? onRetry}) {
    return ErrorState(
      key: key,
      icon: Icons.timer_off,
      title: 'Délai dépassé',
      description: 'Le serveur met trop de temps à répondre.',
      onRetry: onRetry,
    );
  }

  /// Erreur générique.
  factory ErrorState.generic({
    Key? key,
    String? message,
    VoidCallback? onRetry,
  }) {
    return ErrorState(
      key: key,
      title: 'Une erreur est survenue',
      description: message,
      onRetry: onRetry,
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
              width: 115,
              height: 115,
              decoration: BoxDecoration(
                color: colorScheme.errorContainer.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 64,
                color: colorScheme.error,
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
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}