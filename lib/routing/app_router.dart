/// Configuration complète du router GoRouter.
///
/// Gère :
/// - Routes publiques (login, register, etc.)
/// - Routes protégées (dashboard, animaux, RDV, etc.)
/// - Redirections selon l'état d'authentification
/// - Shell routes avec bottom navigation
/// - Routes avec paramètres dynamiques
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../config/app_routes.dart';
import '../features/accounting/screens/accounting_screen.dart';
import '../features/animals/screens/animal_create_screen.dart';
import '../features/animals/screens/animal_detail_screen.dart';
import '../features/animals/screens/animal_edit_screen.dart';
import '../features/animals/screens/animals_list_screen.dart';
import '../features/appointments/screens/appointment_create_screen.dart';
import '../features/appointments/screens/appointment_detail_screen.dart';
import '../features/appointments/screens/appointment_proposals_screen.dart';
import '../features/appointments/screens/appointment_summary_screen.dart';
import '../features/appointments/screens/appointments_screen.dart';
import '../features/appointments/screens/signalements_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/reset_password_screen.dart';
import '../features/auth/screens/verify_email_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/hospitalizations/screens/hospitalization_detail_screen.dart';
import '../features/hospitalizations/screens/hospitalizations_screen.dart';
import '../features/inventory/screens/inventory_screen.dart';
import '../features/medical/screens/medical_report_screen.dart';
import '../features/notifications/screens/notifications_screen.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/splash/screens/splash_screen.dart';
import '../features/staff/screens/staff_list_screen.dart';
import '../providers/auth_provider.dart';
import '../shared/widgets/scaffold/app_scaffold.dart';
import 'route_guards.dart';

/// Configuration du router GoRouter.
class AppRouter {
  AppRouter._();

  /// Clé du navigator pour accéder au router depuis n'importe où.
  static final GlobalKey<NavigatorState> _rootNavigatorKey =
  GlobalKey<NavigatorState>(debugLabel: 'root');

  static final GlobalKey<NavigatorState> _shellNavigatorKey =
  GlobalKey<NavigatorState>(debugLabel: 'shell');

  /// Instance du router.
  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    redirect: _globalRedirect,
    routes: [
      // =====================================================================
      // 🚀 Splash (pas de guard — gère sa propre redirection)
      // =====================================================================
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // =====================================================================
      // 🔐 Routes d'authentification (GuestGuard — redirige si connecté)
      // =====================================================================
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        redirect: RouteGuards.requireGuest,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        redirect: RouteGuards.requireGuest,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgotPassword',
        redirect: RouteGuards.requireGuest,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        name: 'resetPassword',
        redirect: RouteGuards.requireGuest,
        builder: (context, state) {
          final token = state.uri.queryParameters['token'];
          final email = state.uri.queryParameters['email'];
          return ResetPasswordScreen(token: token, email: email);
        },
      ),

      // =====================================================================
      // 📧 Vérification email (auth requise mais email non vérifié)
      // =====================================================================
      GoRoute(
        path: AppRoutes.verifyEmail,
        name: 'verifyEmail',
        redirect: RouteGuards.requireAuth,
        builder: (context, state) => const VerifyEmailScreen(),
      ),

      // =====================================================================
      // 🎯 Onboarding (auth requise + email vérifié)
      // =====================================================================
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        redirect: (context, state) {
          final authRedirect = RouteGuards.requireAuth(context, state);
          if (authRedirect != null) return authRedirect;
          return RouteGuards.requireEmailVerified(context, state);
        },
        builder: (context, state) => const OnboardingScreen(),
      ),

      // =====================================================================
      // 🏠 Shell Route avec Bottom Navigation (Auth + Email + Onboarding)
      // =====================================================================
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        redirect: RouteGuards.requireFullyAuthenticated,
        builder: (context, state, child) => AppScaffold(child: child),
        routes: [
          // Dashboard
          GoRoute(
            path: AppRoutes.dashboard,
            name: 'dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),

          // =================================================================
          // 🐾 Animaux
          // =================================================================
          GoRoute(
            path: AppRoutes.animals,
            name: 'animals',
            builder: (context, state) => const AnimalsListScreen(),
          ),
          GoRoute(
            path: AppRoutes.animalCreate,
            name: 'animalCreate',
            builder: (context, state) => const AnimalCreateScreen(),
          ),
          GoRoute(
            path: AppRoutes.animalDetail,
            name: 'animalDetail',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return AnimalDetailScreen(animalId: id);
            },
          ),
          GoRoute(
            path: AppRoutes.animalEdit,
            name: 'animalEdit',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return AnimalEditScreen(animalId: id);
            },
          ),

          // =================================================================
          // 📅 Rendez-vous & Signalements
          // =================================================================
          GoRoute(
            path: AppRoutes.appointments,
            name: 'appointments',
            builder: (context, state) => const AppointmentsScreen(),
          ),
          GoRoute(
            path: AppRoutes.appointmentCreate,
            name: 'appointmentCreate',
            builder: (context, state) => const AppointmentCreateScreen(),
          ),
          GoRoute(
            path: AppRoutes.appointmentDetail,
            name: 'appointmentDetail',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return AppointmentDetailScreen(appointmentId: id);
            },
          ),
          GoRoute(
            path: AppRoutes.appointmentSummary,
            name: 'appointmentSummary',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return AppointmentSummaryScreen(appointmentId: id);
            },
          ),
          GoRoute(
            path: AppRoutes.appointmentProposals,
            name: 'appointmentProposals',
            builder: (context, state) => const AppointmentProposalsScreen(),
          ),
          GoRoute(
            path: AppRoutes.signalements,
            name: 'signalements',
            builder: (context, state) => const SignalementsScreen(),
          ),

          // =================================================================
          // 🩺 Dossier médical
          // =================================================================
          GoRoute(
            path: AppRoutes.medicalReport,
            builder: (context, state) {
              final actId = state.pathParameters['actId']!;
              final actType = state.uri.queryParameters['type'] ?? 'CONSULTATION';
              return MedicalReportScreen(actId: actId, actType: actType);
            },
          ),

          // =================================================================
          // 🏥 Hospitalisations
          // =================================================================
          GoRoute(
            path: AppRoutes.hospitalizations,
            name: 'hospitalizations',
            builder: (context, state) => const HospitalizationsScreen(),
          ),
          GoRoute(
            path: AppRoutes.hospitalizationDetail,
            name: 'hospitalizationDetail',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return HospitalizationDetailScreen(hospitalizationId: id);
            },
          ),

          // =================================================================
          // 💰 Comptabilité (PIN requis)
          // =================================================================
          GoRoute(
            path: AppRoutes.accounting,
            name: 'accounting',
            redirect: RouteGuards.requirePin,
            builder: (context, state) => const AccountingScreen(),
          ),

          // =================================================================
          // 📦 Inventaire
          // =================================================================
          GoRoute(
            path: AppRoutes.inventory,
            name: 'inventory',
            builder: (context, state) => const InventoryScreen(),
          ),

          // =================================================================
          // 🔔 Notifications
          // =================================================================
          GoRoute(
            path: AppRoutes.notifications,
            name: 'notifications',
            builder: (context, state) => const NotificationsScreen(),
          ),

          // =================================================================
          // 👥 Staff (VET requis)
          // =================================================================
          GoRoute(
            path: AppRoutes.staff,
            name: 'staff',
            redirect: RouteGuards.requireRole(['VET']),
            builder: (context, state) => const StaffListScreen(),
          ),

          // =================================================================
          // 👤 Profil & Paramètres
          // =================================================================
          GoRoute(
            path: AppRoutes.profile,
            name: 'profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: AppRoutes.settings,
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => _ErrorScreen(error: state.error),
  );

  /// Redirection globale selon l'état d'authentification.
  static String? _globalRedirect(BuildContext context, GoRouterState state) {
    // Ne pas rediriger sur splash
    if (state.matchedLocation == AppRoutes.splash) return null;

    final auth = context.read<AuthProvider>();
    final isAuthenticated = auth.status == AuthStatus.authenticated;
    final isAuthRoute = state.matchedLocation == AppRoutes.login ||
        state.matchedLocation == AppRoutes.register ||
        state.matchedLocation == AppRoutes.forgotPassword ||
        state.matchedLocation == AppRoutes.resetPassword;

    // Si authentifié et sur route d'auth → rediriger vers dashboard
    if (isAuthenticated && isAuthRoute) {
      return AppRoutes.dashboard;
    }

    return null;
  }
}

/// Écran d'erreur 404.
class _ErrorScreen extends StatelessWidget {
  final Exception? error;

  const _ErrorScreen({this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page introuvable')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              '404 - Page introuvable',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            if (error != null)
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.go(AppRoutes.dashboard),
              child: const Text('Retour à l\'accueil'),
            ),
          ],
        ),
      ),
    );
  }
}