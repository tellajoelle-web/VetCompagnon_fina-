/// Constantes de routes pour GoRouter.
///
/// Centralise tous les chemins de navigation de l'application.
class AppRoutes {
  AppRoutes._();

  // =========================================================================
  // Routes publiques (non authentifiées)
  // =========================================================================

  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String verifyEmail = '/verify-email';

  // =========================================================================
  // Routes d'onboarding (authentifiées, setup incomplet)
  // =========================================================================

  static const String onboarding = '/onboarding';

  // =========================================================================
  // Routes protégées (authentifiées, setup complet)
  // =========================================================================

  static const String dashboard = '/dashboard';
  static const String animals = '/animals';
  static const String animalCreate = '/animals/create';
  static const String animalDetail = '/animals/:id';
  static const String animalEdit = '/animals/:id/edit';

  static const String appointments = '/appointments';
  static const String appointmentCreate = '/appointments/create';
  static const String appointmentDetail = '/appointments/:id';
  static const String appointmentSummary = '/appointments/:id/summary';
  static const String appointmentProposals = '/appointments/proposals';
  static const String signalements = '/signalements';

  static const String medicalReport = '/medical-report/:actId';

  static const String hospitalizations = '/hospitalizations';
  static const String hospitalizationDetail = '/hospitalizations/:id';

  static const String accounting = '/accounting';
  static const String inventory = '/inventory';
  static const String notifications = '/notifications';

  static const String staff = '/staff';
  static const String profile = '/profile';
  static const String settings = '/settings';

  // =========================================================================
  // Helpers pour routes avec paramètres
  // =========================================================================

  static String animalDetailWithId(String id) => '/animals/$id';
  static String animalEditWithId(String id) => '/animals/$id/edit';
  static String appointmentDetailWithId(String id) => '/appointments/$id';
  static String appointmentSummaryWithId(String id) => '/appointments/$id/summary';
  static String medicalReportWithId(String actId) => '/medical-report/$actId';
  static String hospitalizationDetailWithId(String id) => '/hospitalizations/$id';
}