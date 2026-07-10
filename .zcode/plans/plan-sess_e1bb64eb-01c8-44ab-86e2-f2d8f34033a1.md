# Plan — Application Flutter VetCompagnon (côté clinique)

## Périmètre confirmé
- **Rôles cibles** : `VET`, `SUPERVISOR`, `SUPPLIER` + gestion de clinique. (Le rôle CLIENT est hors périmètre — application distincte « My Petty ».)
- **Auth** : email/mot de passe uniquement (inscription, login, OTP, forgot/reset). Pas de bouton Google.
- **iOS** : configuration native complète pour compilation sur macOS/Xcode. Vérifications locales limitées à Android (`flutter build apk`), `flutter analyze`, `flutter test`.

## Décisions techniques clés
- **State management** : `provider` (ChangeNotifier) — comme exigé. Logique métier hors widgets. (On abandonne Riverpod présent dans le pubspec actuel.)
- **Modèles** : classes Dart simples avec `fromJson`/`toJson`/`copyBy` — **sans code generation** (pas de Freezed/json_serializable/build_runner) pour fiabiliser `flutter build apk` et accélérer les itérations.
- **Réseau** : Dio + intercepteurs (auth/refresh/retry, logs debug, erreurs).
- **Routage** : GoRouter avec redirect d'auth et `refreshListenable`.
- **Stockage** : `flutter_secure_storage` (JWT, refresh, session PIN) + `shared_preferences` (prefs) + cache local hors-ligne (`connectivity_plus` + `path_provider`).

## Stack finale (pubspec)
Garder : dio, pretty_dio_logger, go_router, flutter_secure_storage, onesignal_flutter, google_fonts, flutter_svg, cached_network_image, flutter_animate, shimmer, google_nav_bar, intl, image_picker, file_picker, url_launcher.
Ajouter : **provider, shared_preferences, connectivity_plus, path_provider, fl_chart**.
Dev : flutter_lints, **flutter_launcher_icons, flutter_native_splash**.
Retirer : flutter_riverpod, riverpod_annotation, freezed_annotation, json_annotation, build_runner, freezed, json_serializable, riverpod_generator, custom_lint, riverpod_lint.

## Architecture (Feature-First)
```
lib/
  main.dart, app.dart
  config/            (app_config: baseUrl, onesignalAppId, r2BaseUrl; app_routes)
  core/
    constants/ (api_endpoints = les ~80 paths), errors/, network/ (api_client,
                auth_interceptor [inject token + refresh 401 + retry queue + logout],
                logging_interceptor [debug], error_interceptor),
    storage/ (secure_storage_service, storage_service),
    cache/ (local_cache_service), utils/ (result, validators, date/money/connectivity),
    theme/ (app_theme MD3 vert, app_colors, app_text_styles)
  data/
    models/  (auth, animals, appointments, medical, hospitalizations,
              inventory, accounting, notifications, clinic)
    repositories/ (auth, animals, appointments, medical, hospitalizations,
                   inventory, accounting, notifications, staff, clinic)
  services/ (auth_service, onesignal_service, session_service)
  providers/ (auth, animals, appointments, medical, hospitalizations,
              inventory, accounting, notifications, staff, clinic — ChangeNotifier)
  routing/ (app_router, route_guards)
  shared/ (widgets: skeleton, empty_state, error_state, loading_overlay, app_button,
           app_text_field, status_chip, section_card; dialogs; feedback: snackbars/bottom_sheets)
  features/ (splash, onboarding, auth, dashboard, animals, appointments, medical,
             hospitalizations, inventory, accounting, notifications, staff, profile, settings)
```

## Configuration native (Phase 0)
- **Android** : `applicationId`+`namespace` → `com.vetcompagnon.mobile` ; renommer le package Kotlin + `MainActivity` ; nom app « VetCompagnon » ; permissions INTERNET/ACCESS_NETWORK_STATE/POST_NOTIFICATIONS ; `<queries>` pour http (url_launcher) ; placeholders OneSignal ; icônes via flutter_launcher_icons (logo).
- **iOS** : bundle id `com.vetcompagnon.mobile` ; `CFBundleDisplayName` = VetCompagnon ; Info.plist (NSCameraUsageDescription, NSPhotoLibraryUsageDescription, URL schemes) ; `Runner.entitlements` (aps-environment) ; CocoaPods (dépendances natives OneSignal) ; étapes manuelles Xcode documentées (signing, Push Notification capability).
- **Splash/Launcher** : générés depuis `assets/images/logo.png`.

## Phases de livraison (chacune laisse une app qui compile + `flutter analyze` propre)
- **Phase 0 — Fondation** : pubspec, config native, core (theme/network/storage/cache/utils/errors), ApiClient + intercepteurs (refresh/retry), AuthService + OneSignalService, AuthProvider, GoRouter (auth guard), widgets partagés, Splash + Login + Register + ForgotPassword + ResetPassword + VerifyEmail (OTP). Icônes/splash. ✓ `flutter analyze` + `flutter build apk`.
- **Phase 1 — Onboarding/Profil/Paramètres/Notifications** : onboarding VET (stepper clinique + upload documents DIPLOMA/LICENSE) et SUPPLIER ; profil (GET/PATCH me, photo, mot de passe, PIN setup/verify) ; paramètres ; centre de notifications (liste, read, read-all, badge non-lus).
- **Phase 2 — Dashboard/Staff/Clinique/Animaux/Dictionnaire** : accueil VET (KPI, alertes, accès rapides) ; gestion staff (invite/révoquer/réactiver) ; création client fictif ; animaux de la clinique (liste/détail/créer/éditer/archiver/pesée/courbe de poids fl_chart/résumé dossier) ; sélecteurs espèces/races.
- **Phase 3 — Agenda / Signalements / Propositions** : rendez-vous (liste filtrée, créer/modifier/démarrer/clôturer/annuler, détail, **résumé consolidé**) ; signalements reçus (liste/détail/changement statut) ; propositions (liste, répondre accept/reschedule).
- **Phase 4 — Actes médicaux (9 types)** : consultation directe + traitements ; formulaires de rapport pour CONSULTATION/VACCINATION/SURGERY/EMERGENCY/FOLLOW_UP/GROOMING/RADIOLOGY/ANALYSIS/OTHER (via `POST /medical-acts/{id}/report`) ; ajout d'acte à un RDV ; pièces jointes médicales ; délivrance ordonnance ; visionneuse de visite multi-actes.
- **Phase 5 — Hospitalisations** : tableau de bord (plan des cages), admission, détail, logs cliniques (constantes), sortie, facturation du séjour.
- **Phase 6 — Stock & Ventes** : catalogue (CRUD/archive), catégories, catalogue de référence (recherche + import unitaire/masse), mouvements (ajustements IN/OUT, historique), alertes ; ventes (déclarer, historique, signalement anomalie).
- **Phase 7 — Comptabilité** : dashboard (KPI BFF), documents (liste/détail/créer/éditer/valider/annuler), paiements, conversion devis→facture, dépenses (liste/création), export CSV, **gate PIN** pour l'accès financier.
- **Phase 8 — Campagnes & finition** : campagnes (envoi VET/SUPPLIER, liste par rôle), raffinement cache hors-ligne + synchro, passe finale `flutter analyze` + `build apk` + configuration iOS prête pour Mac.

## Méthode de vérification (après chaque phase)
1. `flutter pub get` 2. `flutter analyze` (0 erreur critique) 3. `flutter build apk` 4. corriger en boucle jusqu'au vert. iOS : fichiers préparés, build vérifié sur Mac (hors portée Windows).

## Note d'honnêteté
C'est un projet de grande ampleur (~80 endpoints, 9 modules). Je l'exécute phase par phase en gardant l'app compilable à chaque frontière, et je continue d'avancer jusqu'à couvrir l'ensemble du périmètre clinique. Les éléments que je ne peux pas vérifier ici (build iOS, signatures, fichiers Firebase — non requis) seront préparés et documentés pour exécution manuelle sur Mac.

Détails fins intégrés dès le départ : enveloppe `{status,message,data}` + variantes (notifications `{success,data}`, erreurs 422 `errors`, pagination Laravel, décimales en string pour poids/température, chemins R2 relatifs à préfixer avec détection http).