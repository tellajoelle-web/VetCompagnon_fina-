/// Centralisation de tous les endpoints de l'API VetCompagnon.
///
/// Chaque module dispose de sa propre classe statique pour faciliter
/// la navigation et la maintenance. Les chemins sont relatifs à
/// [AppConfig.apiBaseUrl] (ex: `/api/v1`).
class ApiEndpoints {
  ApiEndpoints._();

  // =========================================================================
  // 🔐 AUTHENTIFICATION — Module 1
  // =========================================================================

  static const String authBase = '/auth';
  static const String register = '$authBase/register';
  static const String login = '$authBase/login';
  static const String googleLogin = '$authBase/google';
  static const String refreshToken = '$authBase/refresh';
  static const String logout = '$authBase/logout';
  static const String verifyEmail = '$authBase/verify-email';
  static const String resendVerification = '$authBase/resend-verification';
  static const String forgotPassword = '$authBase/forgot-password';
  static const String resetPassword = '$authBase/reset-password';

  // =========================================================================
  // 👤 PROFIL UTILISATEUR — Module 1 (suite)
  // =========================================================================

  static const String me = '/me';
  static const String mePassword = '$me/password';
  static const String mePinSetup = '$me/pin/setup';
  static const String mePinVerify = '$me/pin/verify';
  static const String meAppointments = '$me/appointments';
  static const String meHospitalizations = '$me/hospitalizations';

  /// Endpoint dynamique pour le détail d'une hospitalisation client.
  static String meHospitalizationDetail(String id) => '$meHospitalizations/$id';

  // =========================================================================
  // 🏥 ONBOARDING — Module 1 (suite)
  // =========================================================================

  static const String onboardingBase = '/onboarding';
  static const String onboardingClinic = '$onboardingBase/clinic';
  static const String onboardingSupplier = '$onboardingBase/supplier';
  static const String onboardingDocuments = '$onboardingBase/documents';

  // =========================================================================
  // 👥 STAFF & CLIENTS — Module 1 (suite)
  // =========================================================================

  static const String clinicBase = '/clinic';
  static const String clinicStaff = '$clinicBase/staff';
  static const String clinicClientsFictive = '$clinicBase/clients/fictive';

  /// Endpoint dynamique pour révoquer un membre du staff.
  static String clinicStaffRevoke(String id) => '$clinicStaff/$id';

  /// Endpoint dynamique pour réactiver un membre du staff.
  static String clinicStaffReactivate(String id) => '$clinicStaff/$id/reactivate';

  // =========================================================================
  // 🛠️ ADMIN — Module 1 (suite)
  // =========================================================================

  static const String adminBase = '/admin';

  /// Endpoint dynamique pour activer un fournisseur.
  static String adminSupplierActivate(String id) =>
      '$adminBase/suppliers/$id/activate';

  // =========================================================================
  // 🐾 ANIMAUX — Module 2
  // =========================================================================

  static const String animals = '/animals';

  /// Endpoint dynamique pour le détail d'un animal.
  static String animalDetail(String id) => '$animals/$id';

  /// Endpoint dynamique pour enregistrer une pesée.
  static String animalWeight(String id) => '$animals/$id/weight';

  /// Endpoint dynamique pour l'historique de poids.
  static String animalWeightHistory(String id) => '$animals/$id/weight/history';

  /// Endpoint dynamique pour le dossier médical d'un animal.
  static String animalMedicalRecords(String id) => '$animals/$id/medical-records';

  // =========================================================================
  // 📚 DICTIONNAIRES — Module 2 (suite)
  // =========================================================================

  static const String dictionaryBase = '/dictionary';
  static const String dictionarySpecies = '$dictionaryBase/species';

  /// Endpoint dynamique pour les races d'une espèce.
  static String dictionaryBreeds(String speciesId) =>
      '$dictionaryBase/breeds/$speciesId';

  // =========================================================================
  // 📅 RENDEZ-VOUS & SIGNALEMENTS — Module 3
  // =========================================================================

  static const String appointments = '/appointments';

  /// Endpoint dynamique pour le détail d'un RDV.
  static String appointmentDetail(String id) => '$appointments/$id';

  /// Endpoint dynamique pour annuler un RDV.
  static String appointmentCancel(String id) => '$appointments/$id/cancel';

  /// Endpoint dynamique pour clôturer un RDV.
  static String appointmentComplete(String id) => '$appointments/$id/complete';

  /// Endpoint dynamique pour démarrer un RDV.
  static String appointmentStart(String id) => '$appointments/$id/start';

  /// Endpoint dynamique pour le résumé d'un RDV.
  static String appointmentSummary(String id) => '$appointments/$id/summary';

  // =========================================================================
  // 🚨 SIGNALEMENTS — Module 3 (suite)
  // =========================================================================

  static const String signalements = '/signalements';

  /// Endpoint dynamique pour le détail d'un signalement.
  static String signalementDetail(String id) => '$signalements/$id';

  /// Endpoint dynamique pour mettre à jour le statut d'un signalement.
  static String clinicSignalementStatus(String id) =>
      '$clinicBase/signalements/$id/status';

  static const String clinicSignalements = '$clinicBase/signalements';

  // =========================================================================
  // 💡 PROPOSITIONS DE RDV — Module 3 (suite)
  // =========================================================================

  static const String appointmentProposals = '/appointment-proposals';
  static const String clinicAppointmentProposals =
      '$clinicBase/appointment-proposals';

  /// Endpoint dynamique pour répondre à une proposition.
  static String clinicAppointmentProposalRespond(String id) =>
      '$clinicAppointmentProposals/$id/respond';

  // =========================================================================
  // 🩺 ACTES MÉDICAUX — Dossiers Médicaux
  // =========================================================================

  static const String consultations = '/consultations';

  /// Endpoint dynamique pour le détail d'une consultation.
  static String consultationDetail(String id) => '$consultations/$id';

  /// Endpoint dynamique pour ajouter des traitements.
  static String consultationTreatments(String id) =>
      '$consultations/$id/treatments';

  static const String medicalActs = '/medical-acts';

  /// Endpoint dynamique pour enregistrer le rapport d'un acte médical.
  static String medicalActReport(String id) => '$medicalActs/$id/report';

  /// Endpoint dynamique pour supprimer un acte médical.
  static String medicalActDelete(String id) => '$medicalActs/$id';

  static const String medicalReports = '/medical-reports';

  /// Endpoint dynamique pour ajouter une pièce jointe à un rapport.
  static String medicalReportAttachments(String id) =>
      '$medicalReports/$id/attachments';

  /// Endpoint dynamique pour délivrer une ordonnance.
  static String prescriptionDispense(String id) => '/prescriptions/$id/dispense';

  // =========================================================================
  // 🏥 HOSPITALISATIONS — Module Hospitalisations
  // =========================================================================

  static const String hospitalizations = '/hospitalizations';

  /// Endpoint dynamique pour admettre un animal (via RDV).
  static String hospitalizationAdmit(String appointmentId) =>
      '$appointments/$appointmentId/hospitalizations';

  /// Endpoint dynamique pour le détail d'une hospitalisation.
  static String hospitalizationDetail(String id) => '$hospitalizations/$id';

  /// Endpoint dynamique pour enregistrer un log clinique.
  static String hospitalizationLog(String id) => '$hospitalizations/$id/logs';

  /// Endpoint dynamique pour la sortie clinique.
  static String hospitalizationDischarge(String id) =>
      '$hospitalizations/$id/discharge';

  /// Endpoint dynamique pour facturer un séjour.
  static String hospitalizationBill(String id) => '$hospitalizations/$id/bill';

  // =========================================================================
  // 💰 COMPTABILITÉ — Module 11
  // =========================================================================

  static const String accountingBase = '/accounting';
  static const String accountingDashboard = '$accountingBase/dashboard';
  static const String accountingDocuments = '$accountingBase/documents';
  static const String accountingExport = '$accountingBase/export';
  static const String accountingExpenses = '$accountingBase/expenses';

  /// Alias équivalent pour les dépenses (recommandé pour gestion stock).
  static const String clinicExpenses = '$clinicBase/expenses';

  /// Endpoint dynamique pour le détail d'un document comptable.
  static String accountingDocumentDetail(String id) =>
      '$accountingDocuments/$id';

  /// Endpoint dynamique pour valider un document.
  static String accountingDocumentValidate(String id) =>
      '$accountingDocuments/$id/validate';

  /// Endpoint dynamique pour enregistrer un paiement.
  static String accountingDocumentPayment(String id) =>
      '$accountingDocuments/$id/payments';

  /// Endpoint dynamique pour convertir un devis en facture.
  static String accountingDocumentConvert(String id) =>
      '$accountingDocuments/$id/convert-to-invoice';

  /// Endpoint dynamique pour annuler un document.
  static String accountingDocumentCancel(String id) =>
      '$accountingDocuments/$id/cancel';

  // =========================================================================
  // 📦 INVENTAIRE — Module 8
  // =========================================================================

  static const String clinicInventory = '$clinicBase/inventory';
  static const String clinicInventoryCategories = '$clinicInventory/categories';
  static const String clinicInventoryReference = '$clinicInventory/reference';
  static const String clinicInventoryReferenceImportBulk =
      '$clinicInventoryReference/import-bulk';
  static const String clinicInventoryAlerts = '$clinicInventory/alerts';
  static const String clinicSales = '$clinicBase/sales';

  /// Endpoint dynamique pour le détail d'un produit.
  static String clinicInventoryDetail(String id) => '$clinicInventory/$id';

  /// Endpoint dynamique pour archiver un produit.
  static String clinicInventoryArchive(String id) =>
      '$clinicInventory/$id/archive';

  /// Endpoint dynamique pour les ajustements de stock.
  static String clinicInventoryAdjustments(String id) =>
      '$clinicInventory/$id/adjustments';

  /// Endpoint dynamique pour l'historique des mouvements.
  static String clinicInventoryMovements(String id) =>
      '$clinicInventory/$id/movements';

  /// Endpoint dynamique pour importer un produit de référence.
  static String clinicInventoryReferenceImport(String id) =>
      '$clinicInventoryReference/$id/import';

  /// Endpoint dynamique pour signaler une anomalie sur une vente.
  static String clinicSalesFlagAnomaly(String id) =>
      '$clinicSales/$id/flag-anomaly';

  // =========================================================================
  // 🔔 NOTIFICATIONS — Module 9
  // =========================================================================

  static const String notifications = '/notifications';
  static const String notificationsReadAll = '$notifications/read-all';
  static const String notificationsCampaigns = '$notifications/campaigns';

  /// Endpoint dynamique pour marquer une notification comme lue.
  static String notificationRead(String id) => '$notifications/$id/read';
}