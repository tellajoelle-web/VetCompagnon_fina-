/// Provider d'authentification — état global de l'utilisateur connecté.
library;

import 'package:flutter/foundation.dart';

import '../core/errors/failures.dart';
import '../core/storage/secure_storage_service.dart';
import '../core/storage/storage_service.dart';
import '../core/utils/result.dart';
import '../data/models/auth_response_model.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import '../services/onesignal_service.dart';

/// États possibles du provider d'authentification.
enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  emailVerificationRequired,
  onboardingRequired,
}

/// Provider d'authentification global.
class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;
  final SecureStorageService _secureStorage;
  final StorageService _storage;
  final OneSignalService _oneSignalService;

  AuthProvider({
    required AuthRepository authRepository,
    required SecureStorageService secureStorage,
    required StorageService storage,
    required OneSignalService oneSignalService,
  })  : _authRepository = authRepository,
        _secureStorage = secureStorage,
        _storage = storage,
        _oneSignalService = oneSignalService;

  // =========================================================================
  // État
  // =========================================================================

  AuthStatus _status = AuthStatus.initial;
  AuthStatus get status => _status;

  UserModel? _user;
  UserModel? get user => _user;

  Failure? _failure;
  Failure? get failure => _failure;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _pinSessionToken;
  String? get pinSessionToken => _pinSessionToken;

  String? _pendingUserId;
  String? get pendingUserId => _pendingUserId;

  // =========================================================================
  // Getters helpers
  // =========================================================================

  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isClient => _user?.isClient ?? false;
  bool get isVet => _user?.isVet ?? false;
  bool get isSupervisor => _user?.isSupervisor ?? false;
  bool get isSeller => _user?.isSeller ?? false;
  bool get isSupplier => _user?.isSupplier ?? false;

  bool get needsOnboarding =>
      _user != null &&
          !_user!.isSetupCompleted &&
          (_user!.isVet || _user!.isSupplier);

  bool get needsEmailVerification =>
      _user != null && !_user!.isEmailVerified;

  // =========================================================================
  // Initialisation
  // =========================================================================

  Future<void> checkAuthStatus() async {
    _setStatus(AuthStatus.loading);

    try {
      final hasTokens = await _secureStorage.hasTokens();
      if (!hasTokens) {
        _setStatus(AuthStatus.unauthenticated);
        return;
      }

      final result = await _authRepository.getProfile();
      await result.fold<Future<void>>(
        onSuccess: (user) async {
          _user = user;
          _oneSignalService.login(user.id);
          _setStatus(AuthStatus.authenticated);
        },
        onError: (failure) async {
          final refreshToken = await _secureStorage.getRefreshToken();
          if (refreshToken != null) {
            final refreshResult = await _authRepository.refreshToken(
              refreshToken,
            );
            await refreshResult.fold<Future<void>>(
              onSuccess: (authResponse) async {
                if (authResponse.accessToken != null) {
                  await _secureStorage.saveAccessToken(
                    authResponse.accessToken!,
                  );
                }
                final profileResult = await _authRepository.getProfile();
                await profileResult.fold<Future<void>>(
                  onSuccess: (user) async {
                    _user = user;
                    _oneSignalService.login(user.id);
                    _setStatus(AuthStatus.authenticated);
                  },
                  onError: (_) async {
                    _handleUnauthenticated();
                  },
                );
              },
              onError: (_) async {
                _handleUnauthenticated();
              },
            );
          } else {
            _handleUnauthenticated();
          }
        },
      );
    } catch (e) {
      _handleUnauthenticated();
    }
  }

  void _handleUnauthenticated() {
    _user = null;
    _pinSessionToken = null;
    _setStatus(AuthStatus.unauthenticated);
  }

  // =========================================================================
  // 🔐 Login
  // =========================================================================

  Future<void> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _failure = null;

    final result = await _authRepository.login(
      email: email,
      password: password,
    );

    await result.fold<Future<void>>(
      onSuccess: (authResponse) async {
        await _handleAuthSuccess(authResponse);
      },
      onError: (failure) async {
        _failure = failure;
        if (failure is OnboardingFailure) {
          _setStatus(AuthStatus.onboardingRequired);
        } else if (failure is AuthFailure &&
            failure.missing == 'email_verification') {
          _pendingUserId = failure.data?['user_id'] as String?;
          _setStatus(AuthStatus.emailVerificationRequired);
        } else {
          _setStatus(AuthStatus.unauthenticated);
        }
        _setLoading(false);
      },
    );
  }

  // =========================================================================
  // 📝 Register
  // =========================================================================

  Future<void> register({
    required String email,
    required String password,
    required String role,
    String? firstName,
    String? lastName,
  }) async {
    _setLoading(true);
    _failure = null;

    final result = await _authRepository.register(
      email: email,
      password: password,
      role: role,
      firstName: firstName,
      lastName: lastName,
    );

    await result.fold<Future<void>>(
      onSuccess: (authResponse) async {
        // ✅ CORRECTION : parenthèses explicites pour éviter le conflit ?? et ? :
        _pendingUserId = authResponse.user?.id ??
            (authResponse.missing == 'email_verification'
                ? (authResponse.data?['user_id'] as String?)
                : null);
        _setStatus(AuthStatus.emailVerificationRequired);
        _setLoading(false);
      },
      onError: (failure) async {
        _failure = failure;
        _setStatus(AuthStatus.unauthenticated);
        _setLoading(false);
      },
    );
  }

  // =========================================================================
  // 🌐 Google Login
  // =========================================================================

  Future<void> loginWithGoogle({
    required String idToken,
    String role = 'CLIENT',
  }) async {
    _setLoading(true);
    _failure = null;

    final result = await _authRepository.loginWithGoogle(
      idToken: idToken,
      role: role,
    );

    await result.fold<Future<void>>(
      onSuccess: (authResponse) async {
        await _handleAuthSuccess(authResponse);
      },
      onError: (failure) async {
        _failure = failure;
        if (failure is OnboardingFailure) {
          _setStatus(AuthStatus.onboardingRequired);
        } else {
          _setStatus(AuthStatus.unauthenticated);
        }
        _setLoading(false);
      },
    );
  }

  // =========================================================================
  // 📧 Vérification Email
  // =========================================================================

  Future<bool> verifyEmail({required String code}) async {
    if (_pendingUserId == null) return false;

    _setLoading(true);
    _failure = null;

    final result = await _authRepository.verifyEmail(
      userId: _pendingUserId!,
      code: code,
    );

    bool success = false;
    await result.fold<Future<void>>(
      onSuccess: (authResponse) async {
        success = true;
        await _handleAuthSuccess(authResponse);
      },
      onError: (failure) async {
        _failure = failure;
        _setLoading(false);
      },
    );

    return success;
  }

  Future<bool> resendVerificationCode() async {
    if (_pendingUserId == null) return false;

    _setLoading(true);
    _failure = null;

    final result = await _authRepository.resendVerificationCode(
      _pendingUserId!,
    );

    bool success = false;
    await result.fold<Future<void>>(
      onSuccess: (_) async {
        success = true;
        _setLoading(false);
      },
      onError: (failure) async {
        _failure = failure;
        _setLoading(false);
      },
    );

    return success;
  }

  // =========================================================================
  // 🔑 Mot de passe
  // =========================================================================

  Future<bool> forgotPassword(String email) async {
    _setLoading(true);
    _failure = null;

    final result = await _authRepository.forgotPassword(email);

    bool success = false;
    await result.fold<Future<void>>(
      onSuccess: (_) async {
        success = true;
        _setLoading(false);
      },
      onError: (failure) async {
        _failure = failure;
        _setLoading(false);
      },
    );

    return success;
  }

  Future<bool> resetPassword({
    required String token,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _failure = null;

    final result = await _authRepository.resetPassword(
      token: token,
      email: email,
      password: password,
    );

    bool success = false;
    await result.fold<Future<void>>(
      onSuccess: (_) async {
        success = true;
        _setLoading(false);
      },
      onError: (failure) async {
        _failure = failure;
        _setLoading(false);
      },
    );

    return success;
  }

  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    _setLoading(true);
    _failure = null;

    final result = await _authRepository.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
    );

    bool success = false;
    await result.fold<Future<void>>(
      onSuccess: (_) async {
        success = true;
        _setLoading(false);
      },
      onError: (failure) async {
        _failure = failure;
        _setLoading(false);
      },
    );

    return success;
  }

  // =========================================================================
  // 🔢 PIN
  // =========================================================================

  Future<bool> setupPin(String pin) async {
    _setLoading(true);
    _failure = null;

    final result = await _authRepository.setupPin(pin);

    bool success = false;
    await result.fold<Future<void>>(
      onSuccess: (_) async {
        success = true;
        _user = _user?.copyWith(isPinSet: true);
        _setLoading(false);
      },
      onError: (failure) async {
        _failure = failure;
        _setLoading(false);
      },
    );

    return success;
  }

  Future<bool> verifyPin(String pin) async {
    _setLoading(true);
    _failure = null;

    final result = await _authRepository.verifyPin(pin);

    bool success = false;
    await result.fold<Future<void>>(
      onSuccess: (token) async {
        _pinSessionToken = token;
        success = true;
        _setLoading(false);
      },
      onError: (failure) async {
        _failure = failure;
        _setLoading(false);
      },
    );

    return success;
  }

  void clearPinSession() {
    _pinSessionToken = null;
    notifyListeners();
  }

  // =========================================================================
  // 👤 Profil
  // =========================================================================

  Future<bool> refreshProfile() async {
    final result = await _authRepository.getProfile();

    bool success = false;
    await result.fold<Future<void>>(
      onSuccess: (user) async {
        _user = user;
        success = true;
        notifyListeners();
      },
      onError: (_) async {},
    );

    return success;
  }

  Future<bool> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
  }) async {
    _setLoading(true);
    _failure = null;

    final result = await _authRepository.updateProfile(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
    );

    bool success = false;
    await result.fold<Future<void>>(
      onSuccess: (user) async {
        _user = user;
        success = true;
        _setLoading(false);
      },
      onError: (failure) async {
        _failure = failure;
        _setLoading(false);
      },
    );

    return success;
  }

  // =========================================================================
  // 🚪 Logout
  // =========================================================================

  Future<void> logout() async {
    _setLoading(true);

    final refreshToken = await _secureStorage.getRefreshToken();
    await _authRepository.logout(refreshToken: refreshToken);

    await _secureStorage.clearAll();
    await _storage.clearAll();

    _oneSignalService.logout();

    _user = null;
    _pinSessionToken = null;
    _pendingUserId = null;
    _failure = null;
    _setStatus(AuthStatus.unauthenticated);
    _setLoading(false);
  }

  // =========================================================================
  // 🛠️ Helpers internes
  // =========================================================================

  Future<void> _handleAuthSuccess(AuthResponse authResponse) async {
    if (authResponse.accessToken != null) {
      await _secureStorage.saveAccessToken(authResponse.accessToken!);
    }
    if (authResponse.refreshToken != null) {
      await _secureStorage.saveRefreshToken(authResponse.refreshToken!);
    }

    await _storage.setLoggedIn(true);
    if (authResponse.user != null) {
      await _storage.setUserId(authResponse.user!.id);
      await _storage.setUserRole(authResponse.user!.role);
      await _storage.setUserEmail(authResponse.user!.email);
      await _storage.setEmailVerified(authResponse.user!.isEmailVerified);
      await _storage.setSetupCompleted(authResponse.user!.isSetupCompleted);
      await _storage.setPinSet(authResponse.user!.isPinSet);
      if (authResponse.user!.clinicId != null) {
        await _storage.setClinicId(authResponse.user!.clinicId!);
      }
      if (authResponse.user!.supplierId != null) {
        await _storage.setSupplierId(authResponse.user!.supplierId!);
      }
    }

    _user = authResponse.user;

    if (_user != null &&
        _user!.isEmailVerified &&
        _user!.isSetupCompleted) {
      _oneSignalService.login(_user!.id);
      _setStatus(AuthStatus.authenticated);
    } else if (_user != null && !_user!.isEmailVerified) {
      _setStatus(AuthStatus.emailVerificationRequired);
    } else if (_user != null && !_user!.isSetupCompleted) {
      _setStatus(AuthStatus.onboardingRequired);
    } else {
      _setStatus(AuthStatus.authenticated);
    }

    _setLoading(false);
  }

  void _setStatus(AuthStatus status) {
    _status = status;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void clearFailure() {
    _failure = null;
    notifyListeners();
  }
}