import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:vetcompagnon/app.dart';
import 'package:vetcompagnon/core/network/api_client.dart';
import 'package:vetcompagnon/core/storage/secure_storage_service.dart';
import 'package:vetcompagnon/core/storage/storage_service.dart';
import 'package:vetcompagnon/data/repositories/animal_repository.dart';
import 'package:vetcompagnon/data/repositories/appointment_proposal_repository.dart';
import 'package:vetcompagnon/data/repositories/appointment_repository.dart';
import 'package:vetcompagnon/data/repositories/auth_repository.dart';
import 'package:vetcompagnon/data/repositories/dictionary_repository.dart';
import 'package:vetcompagnon/data/repositories/notification_repository.dart';
import 'package:vetcompagnon/data/repositories/onboarding_repository.dart';
import 'package:vetcompagnon/data/repositories/signalement_repository.dart';
import 'package:vetcompagnon/data/repositories/medical_repository.dart';
import 'package:vetcompagnon/data/repositories/hospitalization_repository.dart';
import 'package:vetcompagnon/data/repositories/inventory_repository.dart';
import 'package:vetcompagnon/data/repositories/accounting_repository.dart';
import 'package:vetcompagnon/data/repositories/staff_repository.dart';
import 'package:vetcompagnon/providers/animal_provider.dart';
import 'package:vetcompagnon/providers/appointment_proposal_provider.dart';
import 'package:vetcompagnon/providers/appointment_provider.dart';
import 'package:vetcompagnon/providers/medical_provider.dart';
import 'package:vetcompagnon/providers/hospitalization_provider.dart';
import 'package:vetcompagnon/providers/inventory_provider.dart';
import 'package:vetcompagnon/providers/accounting_provider.dart';
import 'package:vetcompagnon/providers/auth_provider.dart';
import 'package:vetcompagnon/providers/notification_provider.dart';
import 'package:vetcompagnon/providers/signalement_provider.dart';
import 'package:vetcompagnon/providers/staff_provider.dart';
import 'package:vetcompagnon/services/auth_service.dart';
import 'package:vetcompagnon/services/onesignal_service.dart';
import 'package:vetcompagnon/services/session_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // --- Core singletons ---
  final secureStorage = SecureStorageService();
  final storage = StorageService();

  final apiClient = ApiClient(secureStorage)..init();
  final dio = apiClient.dio;

  // --- Repositories ---
  final authRepository = AuthRepository(dio, secureStorage);
  final notificationRepository = NotificationRepository(dio);
  final onboardingRepository = OnboardingRepository(dio);
  final animalRepository = AnimalRepository(dio);
  final dictionaryRepository = DictionaryRepository(dio);
  final staffRepository = StaffRepository(dio);
  final appointmentRepository = AppointmentRepository(dio);
  final signalementRepository = SignalementRepository(dio);
  final proposalRepository = AppointmentProposalRepository(dio);
  final medicalRepository = MedicalRepository(dio);
  final hospitalizationRepository = HospitalizationRepository(dio);
  final inventoryRepository = InventoryRepository(dio);
  final accountingRepository = AccountingRepository(dio);

  // --- Services ---
  final authService = AuthService(authRepository, secureStorage);
  final oneSignalService = OneSignalService();
  final sessionService = SessionService(secureStorage, storage);

  runApp(
    MultiProvider(
      providers: [
        // Core
        Provider<SecureStorageService>.value(value: secureStorage),
        Provider<StorageService>.value(value: storage),
        Provider<ApiClient>.value(value: apiClient),
        Provider<Dio>.value(value: dio),

        // Repositories
        Provider<AuthRepository>.value(value: authRepository),
        Provider<NotificationRepository>.value(value: notificationRepository),
        Provider<OnboardingRepository>.value(value: onboardingRepository),
        Provider<AnimalRepository>.value(value: animalRepository),
        Provider<DictionaryRepository>.value(value: dictionaryRepository),
        Provider<StaffRepository>.value(value: staffRepository),
        Provider<AppointmentRepository>.value(value: appointmentRepository),
        Provider<SignalementRepository>.value(value: signalementRepository),
        Provider<AppointmentProposalRepository>.value(value: proposalRepository),
        Provider<MedicalRepository>.value(value: medicalRepository),
        Provider<HospitalizationRepository>.value(value: hospitalizationRepository),
        Provider<InventoryRepository>.value(value: inventoryRepository),
        Provider<AccountingRepository>.value(value: accountingRepository),

        // Services
        Provider<AuthService>.value(value: authService),
        Provider<OneSignalService>.value(value: oneSignalService),
        Provider<SessionService>.value(value: sessionService),

        // Providers (ChangeNotifier)
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            authService: authService,
            secureStorageService: secureStorage,
            oneSignalService: oneSignalService,
            sessionService: sessionService,
          ),
        ),
        ChangeNotifierProvider<NotificationProvider>(
          create: (_) => NotificationProvider(notificationRepository),
        ),
        ChangeNotifierProvider<AnimalProvider>(
          create: (_) => AnimalProvider(animalRepository),
        ),
        ChangeNotifierProvider<StaffProvider>(
          create: (_) => StaffProvider(staffRepository),
        ),
        ChangeNotifierProvider<AppointmentProvider>(
          create: (_) => AppointmentProvider(appointmentRepository),
        ),
        ChangeNotifierProvider<SignalementProvider>(
          create: (_) => SignalementProvider(signalementRepository),
        ),
        ChangeNotifierProvider<AppointmentProposalProvider>(
          create: (_) => AppointmentProposalProvider(proposalRepository),
        ),
        ChangeNotifierProvider<InventoryProvider>(
          create: (_) => InventoryProvider(inventoryRepository),
        ),
        ChangeNotifierProvider<AccountingProvider>(
          create: (_) => AccountingProvider(accountingRepository),
        ),
        ChangeNotifierProvider<HospitalizationProvider>(
          create: (_) => HospitalizationProvider(hospitalizationRepository),
        ),
        ChangeNotifierProvider<MedicalProvider>(
          create: (_) => MedicalProvider(medicalRepository),
        ),
      ],
      child: const VetCompagnonApp(),
    ),
  );
}
