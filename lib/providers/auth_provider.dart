import 'package:flutter/foundation.dart';

import 'package:vetcompagnon/core/storage/secure_storage_service.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/user_model.dart';
import 'package:vetcompagnon/services/auth_service.dart';
import 'package:vetcompagnon/services/onesignal_service.dart';
import 'package:vetcompagnon/services/session_service.dart';

/// Reactive authentication state for the UI / router.
///
/// Wraps [AuthService] and exposes the small amount of state the rest of the
/// app cares about: the current user, whether the session is authenticated,
/// the loading flag, and the optional "missing step" the backend may require
/// (`email_verification` or `onboarding_info`) before granting full access.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required this.authService,
    required this.secureStorageService,
    required this.oneSignalService,
    required this.sessionService,
  });

  final AuthService authService;
  final SecureStorageService secureStorageService;
  final OneSignalService oneSignalService;
  final SessionService sessionService;

  // ─── State ───────────────────────────────────────────────────────────────

  UserModel? _user;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _missingStep;
  String? _errorMessage;

  /// User id pending email verification (after register or a partial login).
  String? _pendingUserId;

  // ─── Getters ─────────────────────────────────────────────────────────────

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  UserModel? get user => _user;
  String? get missingStep => _missingStep;
  String? get errorMessage => _errorMessage;
  String? get pendingUserId => _pendingUserId;

  bool get isVet => _user?.role.toUpperCase() == 'VET';
  bool get isSupervisor => _user?.role.toUpperCase() == 'SUPERVISOR';
  bool get isSeller => _user?.role.toUpperCase() == 'SELLER';
  bool get isSupplier => _user?.role.toUpperCase() == 'SUPPLIER';

  // ─── Startup ─────────────────────────────────────────────────────────────

  /// Called once on app start. Validates any stored session against /me.
  Future<void> checkAuth() async {
    _setLoading(true);
    try {
      if (await authService.hasStoredTokens()) {
        final result = await authService.getProfile();
        if (result is Success<UserModel>) {
          _user = result.data;
          _isAuthenticated = true;
        } else {
          await authService.clearSession();
          _isAuthenticated = false;
          _user = null;
        }
      } else {
        _isAuthenticated = false;
        _user = null;
      }
    } catch (e) {
      _setError(e.toString());
      _isAuthenticated = false;
      _user = null;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Login ───────────────────────────────────────────────────────────────

  /// Attempts to authenticate. Handles the three success shapes the backend
  /// may return:
  ///   1. `missing == 'email_verification'` — partial login, no tokens stored.
  ///   2. `missing == 'onboarding_info'`    — tokens stored, user may proceed
  ///      to onboarding.
  ///   3. Normal success                     — fully authenticated.
  Future<void> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await authService.login(email: email, password: password);

      if (result is Failure) {
        _setError(result.errorMessage);
        _isAuthenticated = false;
        return;
      }

      final data = result.data ?? <String, dynamic>{};
      final missing = data['missing'] as String?;

      if (missing == 'email_verification') {
        // No tokens issued yet — remember the user id for the verify screen.
        final nested = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : <String, dynamic>{};
        _pendingUserId = _readString(nested, 'user_id') ?? _readString(data, 'user_id');
        _missingStep = 'email_verification';
        _isAuthenticated = false;
        return;
      }

      if (missing == 'onboarding_info') {
        // Tokens are issued; persist them via the service then route to
        // onboarding.
        await _persistTokensFromMap(data);
        final userMap = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : (data['user'] is Map<String, dynamic>
                ? data['user'] as Map<String, dynamic>
                : null);
        if (userMap != null) {
          _user = _tryParseUser(userMap);
        }
        _missingStep = 'onboarding_info';
        _isAuthenticated = false;
        return;
      }

      // Normal success.
      await _persistTokensFromMap(data);
      final userMap = data['user'] is Map<String, dynamic>
          ? data['user'] as Map<String, dynamic>
          : (data['data'] is Map<String, dynamic>
              ? data['data'] as Map<String, dynamic>
              : null);
      if (userMap != null) {
        _user = _tryParseUser(userMap);
       /* if (_user != null) {
          await oneSignalService.loginWithUser(_user!.id.toString());
        }*/
      }
      _isAuthenticated = true;
      _missingStep = null;
    } catch (e) {
      _setError(e.toString());
      _isAuthenticated = false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Registration ────────────────────────────────────────────────────────

  Future<void> register({
    required String email,
    required String password,
    required String passwordConfirmation,
    required String role,
    String? firstName,
    String? lastName,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await authService.register(
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
        role: role,
        firstName: firstName,
        lastName: lastName,
      );

      if (result is Failure) {
        _setError(result.errorMessage);
        return;
      }

      final data = result.data ?? <String, dynamic>{};
      _pendingUserId = _readString(data, 'user_id');
      _missingStep = 'email_verification';
      _isAuthenticated = false;
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // ─── Email verification ──────────────────────────────────────────────────

  Future<void> verifyEmail({required String code}) async {
    if (_pendingUserId == null) {
      _setError('No user pending verification.');
      return;
    }

    _setLoading(true);
    _setError(null);

    try {
      final result = await authService.verifyEmail(
        userId: _pendingUserId!,
        code: code,
      );

      if (result is Failure) {
        _setError(result.errorMessage);
        return;
      }

      final data = result.data ?? <String, dynamic>{};
      await _persistTokensFromMap(data);

      final userMap = data['user'] is Map<String, dynamic>
          ? data['user'] as Map<String, dynamic>
          : (data['data'] is Map<String, dynamic>
              ? data['data'] as Map<String, dynamic>
              : null);
      if (userMap != null) {
        _user = _tryParseUser(userMap);
      }

      final nextStep = data['next_step'] as String?;
      if (nextStep == 'onboarding_info') {
        _missingStep = 'onboarding_info';
        _isAuthenticated = false;
      } else {
        _missingStep = null;
        _isAuthenticated = true;
        /*if (_user != null) {
          await oneSignalService.loginWithUser(_user!.id.toString());
        }*/
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> resendVerification() async {
    if (_pendingUserId == null) return;
    _setLoading(true);
    _setError(null);
    try {
      final result =
          await authService.resendVerification(userId: _pendingUserId!);
      if (result is Failure) {
        _setError(result.errorMessage);
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // ─── Password reset ──────────────────────────────────────────────────────

  Future<void> forgotPassword({required String email}) async {
    _setLoading(true);
    _setError(null);
    try {
      final result = await authService.forgotPassword(email: email);
      if (result is Failure) {
        _setError(result.errorMessage);
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> resetPassword({
    required String token,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final result = await authService.resetPassword(
        token: token,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      if (result is Failure) {
        _setError(result.errorMessage);
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // ─── Logout / refresh ────────────────────────────────────────────────────

  Future<void> logout() async {
    _setLoading(true);
    try {
      await authService.logout();
    } catch (_) {
      // Best-effort: clear local state regardless of server outcome.
    }
    await oneSignalService.logout();

    _user = null;
    _isAuthenticated = false;
    _missingStep = null;
    _pendingUserId = null;
    _setError(null);
    _setLoading(false);
  }

  /// Re-fetches /me and refreshes the cached user.
  Future<void> refreshUser() async {
    try {
      final result = await authService.getProfile();
      if (result is Success<UserModel>) {
        _user = result.data;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Failed to refresh user profile: $e');
    }
  }

  /// Called by the onboarding flow once it has gathered the missing info.
  void completeOnboarding() {
    _missingStep = null;
    _isAuthenticated = true;
    notifyListeners();
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
  }

  /// Stores access/refresh tokens found in [map] into secure storage.
  Future<void> _persistTokensFromMap(Map<String, dynamic> map) async {
    final accessToken = _readString(map, 'access_token');
    final refreshToken = _readString(map, 'refresh_token');
    final userId = _readString(map, 'user_id');
    if (accessToken != null) {
      await secureStorageService.save(
          SecureStorageService.accessToken, accessToken);
    }
    if (refreshToken != null) {
      await secureStorageService.save(
          SecureStorageService.refreshToken, refreshToken);
    }
    if (userId != null) {
      await secureStorageService.save(SecureStorageService.userId, userId);
    }
  }

  UserModel? _tryParseUser(Map<String, dynamic> json) {
    try {
      return UserModel.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  String? _readString(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value == null) return null;
    return value.toString();
  }
}
