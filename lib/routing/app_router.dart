import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:vetcompagnon/providers/auth_provider.dart';
import 'package:vetcompagnon/features/auth/screens/login_screen.dart';
import 'package:vetcompagnon/features/auth/screens/register_screen.dart';
import 'package:vetcompagnon/features/auth/screens/forgot_password_screen.dart';
import 'package:vetcompagnon/features/auth/screens/reset_password_screen.dart';
import 'package:vetcompagnon/features/auth/screens/verify_email_screen.dart';
import 'package:vetcompagnon/features/dashboard/screens/dashboard_screen.dart';
import 'package:vetcompagnon/features/notifications/screens/notifications_screen.dart';
import 'package:vetcompagnon/features/onboarding/screens/onboarding_screen.dart';
import 'package:vetcompagnon/features/profile/screens/profile_screen.dart';
import 'package:vetcompagnon/features/settings/screens/settings_screen.dart';
import 'package:vetcompagnon/features/animals/screens/animal_create_screen.dart';
import 'package:vetcompagnon/features/animals/screens/animal_detail_screen.dart';
import 'package:vetcompagnon/features/animals/screens/animal_edit_screen.dart';
import 'package:vetcompagnon/features/animals/screens/animals_list_screen.dart';
import 'package:vetcompagnon/features/appointments/screens/appointment_create_screen.dart';
import 'package:vetcompagnon/features/appointments/screens/appointment_detail_screen.dart';
import 'package:vetcompagnon/features/appointments/screens/appointment_proposals_screen.dart';
import 'package:vetcompagnon/features/appointments/screens/appointment_summary_screen.dart';
import 'package:vetcompagnon/features/appointments/screens/appointments_screen.dart';
import 'package:vetcompagnon/features/appointments/screens/signalements_screen.dart';
import 'package:vetcompagnon/features/accounting/screens/accounting_screen.dart';
import 'package:vetcompagnon/features/hospitalizations/screens/hospitalization_detail_screen.dart';
import 'package:vetcompagnon/features/inventory/screens/inventory_screen.dart';
import 'package:vetcompagnon/features/hospitalizations/screens/hospitalizations_screen.dart';
import 'package:vetcompagnon/features/medical/screens/medical_report_screen.dart';
import 'package:vetcompagnon/features/staff/screens/staff_list_screen.dart';
import 'package:vetcompagnon/features/splash/screens/splash_screen.dart';

/// Routeur central de l'application VetCompagnon.
///
/// Utilisation :
/// ```dart
/// final router = AppRouter(authProvider: authProvider).router;
/// ```
class AppRouter {
  AppRouter({required this.authProvider});

  final AuthProvider authProvider;

  GoRouter? _router;

  /// Instance [GoRouter] à passer à [MaterialApp.router].
  GoRouter get router => _router ??= _buildRouter();

  GoRouter _buildRouter() {
    return GoRouter(
      refreshListenable: authProvider,
      initialLocation: '/splash',
      debugLogDiagnostics: false,
      redirect: _redirect,
      routes: [
        // --- Splash ---
        GoRoute(
          path: '/splash',
          name: 'splash',
          builder: (context, state) => const SplashScreen(),
        ),

        // --- Auth ---
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          name: 'register',
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/forgot-password',
          name: 'forgotPassword',
          builder: (context, state) => const ForgotPasswordScreen(),
        ),
        GoRoute(
          path: '/reset-password',
          name: 'resetPassword',
          builder: (context, state) {
            final token = state.uri.queryParameters['token'] ?? '';
            final email = state.uri.queryParameters['email'] ?? '';
            return ResetPasswordScreen(token: token, email: email);
          },
        ),
        GoRoute(
          path: '/verify-email',
          name: 'verifyEmail',
          builder: (context, state) {
            final userId = state.uri.queryParameters['userId'] ?? '';
            return VerifyEmailScreen(userId: userId);
          },
        ),
        GoRoute(
          path: '/onboarding',
          name: 'onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),

        // --- Dashboard (protégé) ---
        GoRoute(
          path: '/dashboard',
          name: 'dashboard',
          builder: (context, state) => const DashboardScreen(),
        ),

        // --- Notifications (protégé) ---
        GoRoute(
          path: '/notifications',
          name: 'notifications',
          builder: (context, state) => const NotificationsScreen(),
        ),

        // --- Profil (protégé) ---
        GoRoute(
          path: '/profile',
          name: 'profile',
          builder: (context, state) => const ProfileScreen(),
        ),

        // --- Paramètres (protégé) ---
        GoRoute(
          path: '/settings',
          name: 'settings',
          builder: (context, state) => const SettingsScreen(),
        ),

        // --- Animaux (protégé) ---
        GoRoute(
          path: '/animals',
          name: 'animals',
          builder: (context, state) => const AnimalsListScreen(),
          routes: [
            GoRoute(
              path: 'create',
              name: 'animalCreate',
              builder: (context, state) => const AnimalCreateScreen(),
            ),
            GoRoute(
              path: ':id',
              name: 'animalDetail',
              builder: (context, state) =>
                  AnimalDetailScreen(animalId: state.pathParameters['id']!),
              routes: [
                GoRoute(
                  path: 'edit',
                  name: 'animalEdit',
                  builder: (context, state) =>
                      AnimalEditScreen(animalId: state.pathParameters['id']!),
                ),
              ],
            ),
          ],
        ),

        // --- Personnel (protégé) ---
        GoRoute(
          path: '/staff',
          name: 'staff',
          builder: (context, state) => const StaffListScreen(),
        ),

        // --- Rendez-vous (protégé) ---
        GoRoute(
          path: '/appointments',
          name: 'appointments',
          builder: (context, state) => const AppointmentsScreen(),
          routes: [
            GoRoute(
              path: 'create',
              name: 'appointmentCreate',
              builder: (context, state) => const AppointmentCreateScreen(),
            ),
            GoRoute(
              path: ':id',
              name: 'appointmentDetail',
              builder: (context, state) =>
                  AppointmentDetailScreen(appointmentId: state.pathParameters['id']!),
              routes: [
                GoRoute(
                  path: 'summary',
                  name: 'appointmentSummary',
                  builder: (context, state) =>
                      AppointmentSummaryScreen(appointmentId: state.pathParameters['id']!),
                ),
              ],
            ),
          ],
        ),

        // --- Signalements (protégé) ---
        GoRoute(
          path: '/signalements',
          name: 'signalements',
          builder: (context, state) => const SignalementsScreen(),
        ),

        // --- Propositions de RDV (protégé) ---
        GoRoute(
          path: '/proposals',
          name: 'proposals',
          builder: (context, state) => const AppointmentProposalsScreen(),
        ),

        // --- Rapport d'acte médical (protégé) ---
        GoRoute(
          path: '/medical-report/:actId/:actType',
          name: 'medicalReport',
          builder: (context, state) => MedicalReportScreen(
            medicalActId: state.pathParameters['actId']!,
            actType: state.pathParameters['actType']!,
          ),
        ),

        // --- Hospitalisations (protégé) ---
        GoRoute(
          path: '/hospitalizations',
          name: 'hospitalizations',
          builder: (context, state) => const HospitalizationsScreen(),
          routes: [
            GoRoute(
              path: ':id',
              name: 'hospitalizationDetail',
              builder: (context, state) =>
                  HospitalizationDetailScreen(hospitalizationId: state.pathParameters['id']!),
            ),
          ],
        ),

        // --- Stock (protégé) ---
        GoRoute(
          path: '/inventory',
          name: 'inventory',
          builder: (context, state) => const InventoryScreen(),
        ),

        // --- Comptabilité (protégé) ---
        GoRoute(
          path: '/accounting',
          name: 'accounting',
          builder: (context, state) => const AccountingScreen(),
        ),

        // --- Signalements (protégé) ---
        GoRoute(
          path: '/signalements',
          name: 'signalements',
          builder: (context, state) => const SignalementsScreen(),
        ),
      ],
    );
  }

  /// Redirection globale basée sur l'état d'authentification.
  String? _redirect(BuildContext context, GoRouterState state) {
    final path = state.matchedLocation;
    final auth = context.read<AuthProvider>();

    // Le splash gère sa propre navigation.
    if (path == '/splash') return null;

    final isAuth = auth.isAuthenticated;
    final publicPaths = {
      '/login',
      '/register',
      '/forgot-password',
      '/reset-password',
      '/verify-email',
    };
    final isPublicPath = publicPaths.contains(path);

    // 1. Étape manquante : email_verification
    if (auth.missingStep == 'email_verification' && path != '/verify-email') {
      return '/verify-email';
    }

    // 2. Étape manquante : onboarding_info
    if (auth.missingStep == 'onboarding_info' && path != '/onboarding') {
      return '/onboarding';
    }

    // 3. Utilisateur authentifié sur une page publique -> dashboard
    if (isAuth && isPublicPath) {
      return '/dashboard';
    }

    // 4. Utilisateur non authentifié sur une page protégée -> login
    if (!isAuth && !isPublicPath && path != '/splash') {
      return '/login';
    }

    return null;
  }
}
