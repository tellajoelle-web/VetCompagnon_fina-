/// Widget racine de l'application VetCompagnon.
///
/// Configure :
/// - Le routeur GoRouter
/// - Les thèmes Material 3 (clair et sombre)
/// - La locale française
library;

import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'routing/app_router.dart';

/// Widget racine de l'application.
class VetCompagnonApp extends StatelessWidget {
  const VetCompagnonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'VetCompagnon',
      debugShowCheckedModeBanner: false,

      // Router GoRouter
      routerConfig: AppRouter.router,

      // Thèmes Material 3
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,

      // Configuration locale
      locale: const Locale('fr', 'FR'),
      supportedLocales: const [
        Locale('fr', 'FR'),
        Locale('en', 'US'),
      ],
    );
  }
}