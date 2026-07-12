/// Guards de routage pour GoRouter.
///
/// Fournit des fonctions de redirection selon l'état d'authentification.
/// Compatible avec l'API native de GoRouter (pas auto_route).
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../config/app_routes.dart';
import '../providers/auth_provider.dart';

/// Helper centralisé pour les guards de routage.
///
/// Toutes les fonctions retournent :
/// - `String?` : chemin de redirection si guard échoue
/// - `null` : navigation autorisée
class RouteGuards {
  RouteGuards._();

  // =========================================================================
  // 🔐 Guard : Utilisateur authentifié requis
  // =========================================================================

  /// Redirige vers `/login` si l'utilisateur n'est pas connecté.
  static String? requireAuth(BuildContext context, GoRouterState state) {
    final auth = context.read<AuthProvider>();

    if (auth.status == AuthStatus.unauthenticated ||
        auth.status == AuthStatus.initial) {
      return AppRoutes.login;
    }

    return null;
  }

  // =========================================================================
  // 🚫 Guard : Utilisateur NON authentifié requis (guest)
  // =========================================================================

  /// Redirige vers `/dashboard` si l'utilisateur est déjà connecté.
  /// Utilisé pour les routes publiques (login, register, etc.).
  static String? requireGuest(BuildContext context, GoRouterState state) {
    final auth = context.read<AuthProvider>();

    if (auth.status == AuthStatus.authenticated) {
      return AppRoutes.dashboard;
    }

    return null;
  }

  // =========================================================================
  // 📧 Guard : Email vérifié requis
  // =========================================================================

  /// Redirige vers `/verify-email` si l'email n'est pas vérifié.
  static String? requireEmailVerified(
      BuildContext context,
      GoRouterState state,
      ) {
    final auth = context.read<AuthProvider>();

    if (auth.status != AuthStatus.authenticated) {
      return AppRoutes.login;
    }

    if (auth.needsEmailVerification &&
        state.matchedLocation != AppRoutes.verifyEmail) {
      return AppRoutes.verifyEmail;
    }

    return null;
  }

  // =========================================================================
  // 🎯 Guard : Onboarding complété requis
  // =========================================================================

  /// Redirige vers `/onboarding` si le setup n'est pas terminé.
  static String? requireOnboardingComplete(
      BuildContext context,
      GoRouterState state,
      ) {
    final auth = context.read<AuthProvider>();

    if (auth.status != AuthStatus.authenticated) {
      return AppRoutes.login;
    }

    if (auth.needsEmailVerification) {
      return AppRoutes.verifyEmail;
    }

    if (auth.needsOnboarding &&
        state.matchedLocation != AppRoutes.onboarding) {
      return AppRoutes.onboarding;
    }

    return null;
  }

  // =========================================================================
  // 👑 Guard : Rôle spécifique requis
  // =========================================================================

  /// Redirige vers `/dashboard` si l'utilisateur n'a pas le rôle requis.
  ///
  /// ✅ CORRECTION : Type de retour `String? Function(...)` au lieu de `String Function(...)`
  static String? Function(BuildContext, GoRouterState) requireRole(
      List<String> allowedRoles, {
        String redirectTo = AppRoutes.dashboard,
      }) {
    return (BuildContext context, GoRouterState state) {
      final auth = context.read<AuthProvider>();

      if (auth.status != AuthStatus.authenticated) {
        return AppRoutes.login;
      }

      final userRole = auth.user?.role;
      if (userRole == null || !allowedRoles.contains(userRole)) {
        return redirectTo;
      }

      return null; // ✅ Maintenant OK car le type de retour est String?
    };
  }

  /// Redirige si l'utilisateur n'a aucun des rôles autorisés.
  static String? Function(BuildContext, GoRouterState) requireAnyRole(
      List<String> allowedRoles, {
        String redirectTo = AppRoutes.dashboard,
      }) {
    return requireRole(allowedRoles, redirectTo: redirectTo);
  }

  // =========================================================================
  // 🔢 Guard : PIN requis pour modules financiers
  // =========================================================================

  /// Redirige vers `/settings` si le PIN n'est pas configuré
  /// (pour les rôles professionnels).
  static String? requirePin(
      BuildContext context,
      GoRouterState state,
      ) {
    final auth = context.read<AuthProvider>();

    if (auth.status != AuthStatus.authenticated) {
      return AppRoutes.login;
    }

    final user = auth.user;
    if (user != null && !user.isClient && !user.isPinSet) {
      return AppRoutes.settings;
    }

    return null;
  }

  // =========================================================================
  // 🏠 Guard combiné : Auth + Email + Onboarding
  // =========================================================================

  /// Guard principal pour toutes les routes protégées.
  /// Vérifie dans l'ordre : auth → email → onboarding.
  static String? requireFullyAuthenticated(
      BuildContext context,
      GoRouterState state,
      ) {
    final auth = context.read<AuthProvider>();

    // 1. Auth requise
    if (auth.status == AuthStatus.unauthenticated ||
        auth.status == AuthStatus.initial) {
      return AppRoutes.login;
    }

    // 2. Email vérifié
    if (auth.needsEmailVerification &&
        state.matchedLocation != AppRoutes.verifyEmail) {
      return AppRoutes.verifyEmail;
    }

    // 3. Onboarding complété
    if (auth.needsOnboarding &&
        state.matchedLocation != AppRoutes.onboarding) {
      return AppRoutes.onboarding;
    }

    return null;
  }
}

/// Extension helper pour vérifier l'état d'auth dans les widgets.
extension AuthGuardHelpers on BuildContext {
  /// Vérifie si l'utilisateur est authentifié.
  bool get isAuthenticated {
    return watch<AuthProvider>().status == AuthStatus.authenticated;
  }

  /// Vérifie si l'utilisateur a le rôle spécifié.
  bool hasRole(String role) {
    return watch<AuthProvider>().user?.role == role;
  }

  /// Vérifie si l'utilisateur a l'un des rôles spécifiés.
  bool hasAnyRole(List<String> roles) {
    final userRole = watch<AuthProvider>().user?.role;
    return userRole != null && roles.contains(userRole);
  }
}