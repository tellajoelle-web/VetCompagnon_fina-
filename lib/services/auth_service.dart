import 'package:vetcompagnon/core/storage/secure_storage_service.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/user_model.dart';
import 'package:vetcompagnon/data/repositories/auth_repository.dart';

/// Plain (non-reactive) authentication service.
///
/// Wraps [AuthRepository] and is responsible for persisting / clearing
/// credentials in [SecureStorageService]. UI state management lives in
/// [AuthProvider]; this class has no listeners.
class AuthService {
  AuthService(this._repo, this._storage);

  final AuthRepository _repo;
  final SecureStorageService _storage;

  // ─── Auth ────────────────────────────────────────────────────────────────

  /// Login and, on a normal success, persist the returned tokens + user id.
  Future<Result<Map<String, dynamic>>> login({
    required String email,
    required String password,
  }) async {
    final result = await _repo.login(email: email, password: password);
    if (result is Success<Map<String, dynamic>>) {
      await _persistSession(result.data);
    }
    return result;
  }

  /// Register a new account. Returns the raw payload (`user_id`, `role`, ...).
  Future<Result<Map<String, dynamic>>> register({
    required String email,
    required String password,
    required String passwordConfirmation,
    required String role,
    String? firstName,
    String? lastName,
  }) {
    return _repo.register(
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
      role: role,
      firstName: firstName,
      lastName: lastName,
    );
  }

  /// Reads the stored refresh token, asks the repo to refresh, and stores the
  /// new access token (and refresh token when the server rotates it).
  Future<Result<Map<String, dynamic>?>> refreshTokens() async {
    final refreshToken = await _storage.get(SecureStorageService.refreshToken);
    if (refreshToken == null || refreshToken.isEmpty) {
      return Result.failure('No refresh token available');
    }

    final result = await _repo.refreshToken(refreshToken);
    if (result is Success<Map<String, dynamic>?> && result.data != null) {
      final data = result.data!;
      final accessToken = _readString(data, 'access_token');
      final newRefresh = _readString(data, 'refresh_token');
      if (accessToken != null) {
        await _storage.save(SecureStorageService.accessToken, accessToken);
      }
      if (newRefresh != null) {
        await _storage.save(SecureStorageService.refreshToken, newRefresh);
      }
    }
    return result;
  }

  /// Logs the user out server-side (best-effort) then clears local storage.
  Future<Result<void>> logout() async {
    final refreshToken = await _storage.get(SecureStorageService.refreshToken);
    final result = await _repo.logout(refreshToken: refreshToken ?? '');
    await _storage.clear();
    return result;
  }

  /// Verify the email of [userId] with [code]. On success, persist the
  /// returned tokens.
  Future<Result<Map<String, dynamic>>> verifyEmail({
    required String userId,
    required String code,
  }) async {
    final result = await _repo.verifyEmail(userId: userId, code: code);
    if (result is Success<Map<String, dynamic>>) {
      await _persistSession(result.data);
    }
    return result;
  }

  Future<Result<void>> resendVerification({required String userId}) {
    return _repo.resendVerification(userId: userId);
  }

  Future<Result<void>> forgotPassword({required String email}) {
    return _repo.forgotPassword(email: email);
  }

  Future<Result<void>> resetPassword({
    required String token,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) {
    return _repo.resetPassword(
      token: token,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
  }

  // ─── Profile ─────────────────────────────────────────────────────────────

  /// Fetches /me and parses the payload into a [UserModel].
  Future<Result<UserModel>> getProfile() async {
    final result = await _repo.getProfile();
    if (result is Success<Map<String, dynamic>>) {
      return Result.success(UserModel.fromJson(result.data));
    }
    final failure = result as Failure;
    return Result.failure(failure.message, failure.statusCode);
  }

  Future<Result<UserModel>> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? photoPath,
  }) {
    return _repo.updateProfile(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      photoPath: photoPath,
    );
  }

  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) {
    return _repo.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
      newPasswordConfirmation: newPasswordConfirmation,
    );
  }

  // ─── PIN ─────────────────────────────────────────────────────────────────

  Future<Result<void>> setupPin({
    required String pinCode,
    required String pinCodeConfirmation,
  }) {
    return _repo.setupPin(
      pinCode: pinCode,
      pinCodeConfirmation: pinCodeConfirmation,
    );
  }

  Future<Result<Map<String, dynamic>>> verifyPin({
    required String pinCode,
  }) {
    return _repo.verifyPin(pinCode: pinCode);
  }

  // ─── Storage helpers ─────────────────────────────────────────────────────

  /// Returns `true` when both access and refresh tokens are present.
  Future<bool> hasStoredTokens() async {
    final access = await _storage.get(SecureStorageService.accessToken);
    final refresh = await _storage.get(SecureStorageService.refreshToken);
    return access != null &&
        access.isNotEmpty &&
        refresh != null &&
        refresh.isNotEmpty;
  }

  /// Clears everything held in secure storage.
  Future<void> clearSession() => _storage.clear();

  // ─── Private ─────────────────────────────────────────────────────────────

  /// Persists tokens + user id from a successful auth payload when present.
  Future<void> _persistSession(Map<String, dynamic> data) async {
    final accessToken = _readString(data, 'access_token');
    final refreshToken = _readString(data, 'refresh_token');
    final userId = _readString(data, 'user_id') ?? _readString(data, 'id');

    if (accessToken != null) {
      await _storage.save(SecureStorageService.accessToken, accessToken);
    }
    if (refreshToken != null) {
      await _storage.save(SecureStorageService.refreshToken, refreshToken);
    }
    if (userId != null) {
      await _storage.save(SecureStorageService.userId, userId);
    }
  }

  String? _readString(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value == null) return null;
    return value.toString();
  }
}
