/// Scaffold principal avec bottom navigation bar.
///
/// Utilisé comme wrapper pour toutes les routes protégées.
/// Affiche la bottom navigation bar avec les onglets principaux.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../config/app_routes.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/notification_provider.dart';

/// Scaffold principal avec bottom navigation.
class AppScaffold extends StatelessWidget {
  final Widget child;

  const AppScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final notificationProvider = context.watch<NotificationProvider>();
    final location = GoRouterState.of(context).matchedLocation;

    // Détermine l'index actif selon la route
    final currentIndex = _calculateCurrentIndex(location);

    // Détermine si la bottom nav doit être affichée
    final showBottomNav = _shouldShowBottomNav(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: showBottomNav
          ? NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) =>
            _onItemTapped(context, index, authProvider),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: const Icon(Icons.pets_outlined),
            selectedIcon: const Icon(Icons.pets),
            label: 'Animaux',
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_today_outlined),
            selectedIcon: const Icon(Icons.calendar_today),
            label: 'RDV',
          ),
          if (authProvider.isVet || authProvider.isSupervisor)
            NavigationDestination(
              icon: Badge(
                isLabelVisible: notificationProvider.unreadCount > 0,
                label: Text('${notificationProvider.unreadCount}'),
                child: const Icon(Icons.notifications_outlined),
              ),
              selectedIcon: const Icon(Icons.notifications),
              label: 'Alertes',
            ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      )
          : null,
    );
  }

  /// Calcule l'index actif selon la route actuelle.
  int _calculateCurrentIndex(String location) {
    if (location == AppRoutes.dashboard || location == '/') return 0;
    if (location.startsWith('/animals')) return 1;
    if (location.startsWith('/appointments') ||
        location.startsWith('/signalements')) {
      return 2;
    }
    if (location.startsWith('/notifications') ||
        location.startsWith('/hospitalizations') ||
        location.startsWith('/accounting') ||
        location.startsWith('/inventory') ||
        location.startsWith('/staff')) {
      return 3;
    }
    if (location.startsWith('/profile') || location.startsWith('/settings')) {
      return 4;
    }
    return 0;
  }

  /// Détermine si la bottom nav doit être affichée.
  bool _shouldShowBottomNav(String location) {
    // Ne pas afficher sur certaines routes
    final hiddenRoutes = [
      AppRoutes.splash,
      AppRoutes.login,
      AppRoutes.register,
      AppRoutes.forgotPassword,
      AppRoutes.resetPassword,
      AppRoutes.verifyEmail,
      AppRoutes.onboarding,
    ];

    return !hiddenRoutes.contains(location);
  }

  /// Gère le tap sur un item de la bottom nav.
  void _onItemTapped(
      BuildContext context,
      int index,
      AuthProvider authProvider,
      ) {
    switch (index) {
      case 0:
        context.go(AppRoutes.dashboard);
        break;
      case 1:
        context.go(AppRoutes.animals);
        break;
      case 2:
        context.go(AppRoutes.appointments);
        break;
      case 3:
        if (authProvider.isVet || authProvider.isSupervisor) {
          context.go(AppRoutes.notifications);
        } else {
          context.go(AppRoutes.notifications);
        }
        break;
      case 4:
        context.go(AppRoutes.profile);
        break;
    }
  }
}