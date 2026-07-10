class ApiEndpoints {
  // ── Base ──────────────────────────────────────────────────────────────────
  static const String base = '/api/v1';

  // ── Auth ───────────────────────────────────────────────────────────────────
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String google = '/auth/google';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String verifyEmail = '/auth/verify-email';
  static const String resendVerification = '/auth/resend-verification';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String profile = '/me';
  static const String updateProfile = '/me';
  static const String changePassword = '/me/password';
  static const String setupPin = '/me/pin/setup';
  static const String verifyPin = '/me/pin/verify';
  static const String googleLogin = '/auth/google';

  // ── Onboarding ────────────────────────────────────────────────────────────
  static const String onboardingClinic = '/onboarding/clinic';
  static const String onboardingSupplier = '/onboarding/supplier';
  static const String uploadDocument = '/onboarding/documents';
  static const String listDocuments = '/onboarding/documents';

  // ── Admin ─────────────────────────────────────────────────────────────────
  static const String activateSupplier = '/admin/suppliers/{id}/activate';

  // ── Clinic Staff ──────────────────────────────────────────────────────────
  static const String listStaff = '/clinic/staff';
  static const String inviteStaff = '/clinic/staff';
  static const String revokeStaff = '/clinic/staff/{id}';
  static const String reactivateStaff = '/clinic/staff/{id}/reactivate';

  // ── Clinic Clients ─────────────────────────────────────────────────────────
  static const String createFictiveClient = '/clinic/clients/fictive';

  // ── Animals ───────────────────────────────────────────────────────────────
  static const String animals = '/animals';
  static const String animalDetail = '/animals/{id}';
  static const String animalWeight = '/animals/{id}/weight';
  static const String animalWeightHistory = '/animals/{id}/weight/history';
  static const String animalMedicalRecords = '/animals/{id}/medical-records';

  // ── Dictionary ─────────────────────────────────────────────────────────────
  static const String species = '/dictionary/species';
  static const String breeds = '/dictionary/breeds/{species_id}';

  // ── Consultations ──────────────────────────────────────────────────────────
  static const String consultations = '/consultations';
  static const String consultationDetail = '/consultations/{id}';
  static const String consultationTreatments = '/consultations/{id}/treatments';

  // ── Medical Acts ───────────────────────────────────────────────────────────
  static const String medicalActReport = '/medical-acts/{id}/report';
  static const String deleteMedicalAct = '/medical-acts/{id}';

  // ── Medical Reports ──────────────────────────────────────────────────────────
  static const String medicalReportAttachments = '/medical-reports/{id}/attachments';

  // ── Medical Attachments ────────────────────────────────────────────────────
  static const String deleteMedicalAttachment = '/medical-attachments/{id}';

  // ── Prescriptions ──────────────────────────────────────────────────────────
  static const String dispensePrescription = '/prescriptions/{id}/dispense';

  // ── Appointments ───────────────────────────────────────────────────────────
  static const String appointments = '/appointments';
  static const String appointmentDetail = '/appointments/{id}';
  static const String createAppointment = '/appointments';
  static const String updateAppointment = '/appointments/{id}';
  static const String cancelAppointment = '/appointments/{id}/cancel';
  static const String completeAppointment = '/appointments/{id}/complete';
  static const String startAppointment = '/appointments/{id}/start';
  static const String appointmentSummary = '/appointments/{id}/summary';
  static const String myAppointments = '/me/appointments';

  // ── Signalements ────────────────────────────────────────────────────────────
  static const String signalements = '/signalements';
  static const String signalementDetail = '/signalements/{id}';
  static const String clinicSignalements = '/clinic/signalements';
  static const String updateSignalementStatus = '/clinic/signalements/{id}/status';

  // ── Proposals ──────────────────────────────────────────────────────────────
  static const String appointmentProposals = '/appointment-proposals';
  static const String clinicProposals = '/clinic/appointment-proposals';
  static const String respondProposal = '/clinic/appointment-proposals/{id}/respond';

  // ── Hospitalizations ───────────────────────────────────────────────────────
  static const String hospitalizations = '/hospitalizations';
  static const String hospitalizationDetail = '/hospitalizations/{id}';
  static const String admitAnimal = '/appointments/{appointmentId}/hospitalizations';
  static const String hospitalizationLogs = '/hospitalizations/{id}/logs';
  static const String dischargeAnimal = '/hospitalizations/{id}/discharge';
  static const String billHospitalization = '/hospitalizations/{id}/bill';
  static const String myHospitalizations = '/me/hospitalizations';
  static const String myHospitalizationDetail = '/me/hospitalizations/{id}';

  // ── Inventory ──────────────────────────────────────────────────────────────
  static const String inventory = '/clinic/inventory';
  static const String inventoryDetail = '/clinic/inventory/{id}';
  static const String createInventoryItem = '/clinic/inventory';
  static const String updateInventoryItem = '/clinic/inventory/{id}';
  static const String archiveInventoryItem = '/clinic/inventory/{id}/archive';
  static const String inventoryCategories = '/clinic/inventory/categories';
  static const String inventoryReference = '/clinic/inventory/reference';
  static const String importReferenceProduct = '/clinic/inventory/reference/{id}/import';
  static const String importReferenceBulk = '/clinic/inventory/reference/import-bulk';
  static const String inventoryAdjustments = '/clinic/inventory/{id}/adjustments';
  static const String inventoryMovements = '/clinic/inventory/{id}/movements';
  static const String inventoryAlerts = '/clinic/inventory/alerts';
  static const String sales = '/clinic/sales';
  static const String saleFlagAnomaly = '/clinic/sales/{id}/flag-anomaly';

  // ── Accounting ─────────────────────────────────────────────────────────────
  static const String accountingDashboard = '/accounting/dashboard';
  static const String documents = '/accounting/documents';
  static const String documentDetail = '/accounting/documents/{id}';
  static const String createDocument = '/accounting/documents';
  static const String updateDocument = '/accounting/documents/{id}';
  static const String validateDocument = '/accounting/documents/{id}/validate';
  static const String cancelDocument = '/accounting/documents/{id}/cancel';
  static const String recordPayment = '/accounting/documents/{id}/payments';
  static const String convertToInvoice = '/accounting/documents/{id}/convert-to-invoice';
  static const String exportCsv = '/accounting/export';
  static const String expenses = '/clinic/expenses';
  static const String createExpense = '/clinic/expenses';

  // ── Notifications ──────────────────────────────────────────────────────────
  static const String notifications = '/notifications';
  static const String readNotification = '/notifications/{id}/read';
  static const String readAllNotifications = '/notifications/read-all';
  static const String campaigns = '/notifications/campaigns';
  static const String createCampaign = '/notifications/campaigns';

  // Private constructor to prevent instantiation
  ApiEndpoints._();
}
