import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:vetcompagnon/core/theme/app_theme.dart';
import 'package:vetcompagnon/providers/auth_provider.dart';
import 'package:vetcompagnon/routing/app_router.dart';
import 'package:vetcompagnon/services/onesignal_service.dart';

/// Root widget for the VetCompagnon application.
///
/// Implemented as a [StatefulWidget] so that [AppRouter] is constructed exactly
/// once (in [initState]) and reused across rebuilds. The router is wired to the
/// [AuthProvider] via `refreshListenable` so that auth-state changes trigger
/// route re-evaluation.
class VetCompagnonApp extends StatefulWidget {
  const VetCompagnonApp({super.key});

  @override
  State<VetCompagnonApp> createState() => _VetCompagnonAppState();
}

class _VetCompagnonAppState extends State<VetCompagnonApp> {
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    // The AuthProvider is available synchronously through MultiProvider
    // (created in main.dart), so it is safe to read it here.
    final authProvider = context.read<AuthProvider>();
    _appRouter = AppRouter(authProvider: authProvider);

    // Kick off push-notification initialization and the auth check.
    //context.read<OneSignalService>().init();
    authProvider.checkAuth();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'VetCompagnon',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      routerConfig: _appRouter.router,
    );
  }
}
