class AppRoutes {
  // Root
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';

  // Auth
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String verifyEmail = '/verify-email';

  // Main
  static const String dashboard = '/dashboard';

  // Animals
  static const String animals = '/animals';
  static const String animalDetail = '/animals/:id';
  static const String animalCreate = '/animals/create';
  static const String animalEdit = '/animals/:id/edit';

  // Appointments
  static const String appointments = '/appointments';
  static const String appointmentDetail = '/appointments/:id';
  static const String appointmentCreate = '/appointments/create';
  static const String appointmentEdit = '/appointments/:id/edit';
  static const String appointmentSummary =
      '/appointments/:id/summary'; // résumé consolidé

  // Medical
  static const String consultationCreate = '/consultations/create';

  // Hospitalizations
  static const String hospitalizations = '/hospitalizations';
  static const String hospitalizationDetail = '/hospitalizations/:id';

  // Inventory
  static const String inventory = '/inventory';
  static const String inventoryDetail = '/inventory/:id';

  // Accounting
  static const String accounting = '/accounting';
  static const String accountingDashboard = '/accounting/dashboard';
  static const String documentDetail = '/accounting/documents/:id';
  static const String documentCreate = '/accounting/documents/create';
  static const String documentEdit = '/accounting/documents/:id/edit';
  static const String expenses = '/accounting/expenses';

  // Notifications
  static const String notifications = '/notifications';

  // Staff
  static const String staff = '/staff';

  // Profile & Settings
  static const String profile = '/profile';
  static const String settings = '/settings';

  // Pin gate (accès modules financiers)
  static const String pinGate = '/pin-gate';
}
