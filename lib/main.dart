/// Point d'entrée de l'application VetCompagnon.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/cache/local_cache_service.dart';
import 'core/network/api_client.dart';
import 'core/storage/secure_storage_service.dart';
import 'core/storage/storage_service.dart';
import 'core/utils/connectivity_helper.dart';
import 'data/repositories/accounting_repository.dart';
import 'data/repositories/animal_repository.dart';
import 'data/repositories/appointment_proposal_repository.dart';
import 'data/repositories/appointment_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/dictionary_repository.dart';
import 'data/repositories/hospitalization_repository.dart';
import 'data/repositories/inventory_repository.dart';
import 'data/repositories/medical_repository.dart';
import 'data/repositories/notification_repository.dart';
import 'data/repositories/onboarding_repository.dart';
import 'data/repositories/signalement_repository.dart';
import 'data/repositories/staff_repository.dart';
import 'providers/accounting_provider.dart';
import 'providers/animal_provider.dart';
import 'providers/appointment_proposal_provider.dart';
import 'providers/appointment_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/hospitalization_provider.dart';
import 'providers/inventory_provider.dart';
import 'providers/medical_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/signalement_provider.dart';
import 'providers/staff_provider.dart';
import 'services/auth_service.dart';
import 'services/cache_service.dart';
import 'services/onesignal_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // =========================================================================
  // 1. Services de base
  // =========================================================================

  final secureStorage = SecureStorageService();
  final storage = StorageService();
  await storage.init();

  final connectivity = ConnectivityHelper();
  await connectivity.init();

  final localCache = LocalCacheService();
  await localCache.init();

  final cacheService = CacheService(
    localCache: localCache,
    connectivity: connectivity,
  );

  final oneSignalService = OneSignalService();
  await oneSignalService.init();

  // =========================================================================
  // 2. Résolution de la dépendance circulaire ApiClient ↔ AuthService
  //
  // Solution : On crée d'abord un ApiClient "à vide" avec un service auth
  // temporaire, puis on crée le vrai AuthService avec ce client, et enfin
  // on remplace le service auth du client par le vrai.
  //
  // Alternative plus propre : utiliser un setter pour injecter l'auth service
  // après construction. Voir ci-dessous.
  // =========================================================================

  // ✅ Solution propre : ApiClient accepte un IAuthService nullable,
  // et on l'injecte après.
  // Pour éviter de modifier ApiClient, on utilise une approche différente :
  // on crée AuthService en premier avec un ApiClient "bootstrappé".

  late final ApiClient apiClient;
  late final AuthService authService;

  // Création en 2 passes :
  // 1. ApiClient sans auth interceptor (mode bootstrap)
  apiClient = ApiClient.bootstrap();

  // 2. AuthService avec cet ApiClient
  authService = AuthService(
    apiClient: apiClient,
    secureStorage: secureStorage,
    storage: storage,
  );

  // 3. On active maintenant l'auth interceptor
  apiClient.enableAuth(authService);

  // =========================================================================
  // 3. Repositories
  // =========================================================================

  final authRepository = AuthRepository(apiClient: apiClient);
  final onboardingRepository = OnboardingRepository(apiClient: apiClient);
  final staffRepository = StaffRepository(apiClient: apiClient);
  final dictionaryRepository = DictionaryRepository(apiClient: apiClient);
  final animalRepository = AnimalRepository(apiClient: apiClient);
  final appointmentRepository = AppointmentRepository(apiClient: apiClient);
  final appointmentProposalRepository =
  AppointmentProposalRepository(apiClient: apiClient);
  final signalementRepository = SignalementRepository(apiClient: apiClient);
  final hospitalizationRepository =
  HospitalizationRepository(apiClient: apiClient);
  final medicalRepository = MedicalRepository(apiClient: apiClient);
  final accountingRepository = AccountingRepository(apiClient: apiClient);
  final inventoryRepository = InventoryRepository(apiClient: apiClient);
  final notificationRepository = NotificationRepository(apiClient: apiClient);

  // =========================================================================
  // 4. Lancement avec MultiProvider
  // =========================================================================

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            authRepository: authRepository,
            secureStorage: secureStorage,
            storage: storage,
            oneSignalService: oneSignalService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AnimalProvider(
            animalRepository: animalRepository,
            dictionaryRepository: dictionaryRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AppointmentProvider(
            appointmentRepository: appointmentRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AppointmentProposalProvider(
            repository: appointmentProposalRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => SignalementProvider(
            repository: signalementRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => HospitalizationProvider(
            repository: hospitalizationRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => MedicalProvider(
            repository: medicalRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AccountingProvider(
            repository: accountingRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => InventoryProvider(
            repository: inventoryRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => StaffProvider(
            repository: staffRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => NotificationProvider(
            repository: notificationRepository,
          ),
        ),
        Provider<SecureStorageService>.value(value: secureStorage),
        Provider<StorageService>.value(value: storage),
        Provider<ConnectivityHelper>.value(value: connectivity),
        Provider<CacheService>.value(value: cacheService),
        Provider<OneSignalService>.value(value: oneSignalService),
        Provider<AuthService>.value(value: authService),
      ],
      child: const VetCompagnonApp(),
    ),
  );
}