/// Écran placeholder "Bientôt disponible" pour les routes non encore implémentées.
library;

import 'package:flutter/material.dart';

/// Écran placeholder générique.
class ComingSoonScreen extends StatelessWidget {
  final String title;
  final String? description;
  final IconData icon;

  const ComingSoonScreen({
    super.key,
    required this.title,
    this.description,
    this.icon = Icons.construction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(title), elevation: 0),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 64, color: colorScheme.primary),
              ),
              const SizedBox(height: 24),
              Text(
                title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                description ??
                    'Cette fonctionnalité est en cours de développement.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Chip(
                avatar: Icon(Icons.schedule, size: 18, color: colorScheme.primary),
                label: const Text('Bientôt disponible'),
                backgroundColor: colorScheme.primaryContainer.withOpacity(0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}