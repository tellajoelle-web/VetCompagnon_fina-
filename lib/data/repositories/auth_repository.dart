/// Repository d'authentification.
library;

import 'package:dio/dio.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/result.dart';
import '../models/auth_response_model.dart';
import '../models/summary_models.dart';
import '../models/user_model.dart';


/// Repository d'authentification.
class AuthRepository {
  final ApiClient _apiClient;

  AuthRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  // =========================================================================
  // 🔐 Login / Register
  // =========================================================================

  Future<Result<AuthResponse>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      return _handleAuthResponse(response);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  Future<Result<AuthResponse>> register({
    required String email,
    required String password,
    required String role,
    String? firstName,
    String? lastName,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/register',
        data: {
          'email': email,
          'password': password,
          'password_confirmation': password,
          'role': role,
          if (firstName != null) 'first_name': firstName,
          if (lastName != null) 'last_name': lastName,
        },
      );
      return _handleAuthResponse(response);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  Future<Result<AuthResponse>> loginWithGoogle({
    required String idToken,
    String role = 'CLIENT',
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/google',
        data: {'id_token': idToken, 'role': role},
      );
      return _handleAuthResponse(response);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  Future<Result<void>> logout({String? refreshToken}) async {
    try {
      await _apiClient.post(
        '/auth/logout',
        data: refreshToken != null ? {'refresh_token': refreshToken} : null,
      );
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  Future<Result<AuthResponse>> refreshToken(String refreshToken) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );
      return _handleAuthResponse(response);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 📧 Vérification email
  // =========================================================================

  Future<Result<AuthResponse>> verifyEmail({
    required String userId,
    required String code,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/verify-email',
        data: {'user_id': userId, 'code': code},
      );
      return _handleAuthResponse(response);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  Future<Result<void>> resendVerificationCode(String userId) async {
    try {
      await _apiClient.post(
        '/auth/resend-verification',
        data: {'user_id': userId},
      );
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 🔑 Mot de passe
  // =========================================================================

  Future<Result<void>> forgotPassword(String email) async {
    try {
      await _apiClient.post('/auth/forgot-password', data: {'email': email});
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  Future<Result<void>> resetPassword({
    required String token,
    required String email,
    required String password,
  }) async {
    try {
      await _apiClient.post('/auth/reset-password', data: {
        'token': token,
        'email': email,
        'password': password,
        'password_confirmation': password,
      });
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      await _apiClient.patch('/me/password', data: {
        'old_password': oldPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPassword,
      });
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 🔢 PIN
  // =========================================================================

  Future<Result<void>> setupPin(String pin) async {
    try {
      await _apiClient.post('/me/pin/setup', data: {
        'pin_code': pin,
        'pin_code_confirmation': pin,
      });
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  Future<Result<String>> verifyPin(String pin) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/me/pin/verify',
        data: {'pin_code': pin},
      );
      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final token = data['pin_session_token'] as String? ?? '';
      return Result.success(token);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 👤 Profil
  // =========================================================================

  Future<Result<UserModel>> getProfile() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>('/me');
      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(UserModel.fromJson(data));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  Future<Result<UserModel>> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
  }) async {
    try {
      final response = await _apiClient.patch<Map<String, dynamic>>('/me', data: {
        if (firstName != null) 'first_name': firstName,
        if (lastName != null) 'last_name': lastName,
        if (phone != null) 'phone': phone,
      });
      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(UserModel.fromJson(data));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 🛠️ Helpers internes
  // =========================================================================

  Result<AuthResponse> _handleAuthResponse(Response<Map<String, dynamic>> response) {
    final rootData = response.data ?? {};
    final nestedData = rootData['data'] as Map<String, dynamic>? ?? {};

    final mergedData = <String, dynamic>{
      ...nestedData,
      ...rootData,
    };

    return Result.success(AuthResponse.fromJson(mergedData));
  }

  Failure _mapDioError(DioException e) {
    final error = e.error;
    if (error is AuthException) {
      return AuthFailure(
        message: error.message,
        missing: error.missing,
        code: error.code,
      );
    }
    if (error is OnboardingRequiredException) {
      return OnboardingFailure(
        message: error.message,
        missing: error.missing!,
      );
    }
    if (error is ValidationException) {
      return ValidationFailure(
        message: error.message,
        errors: error.errors,
      );
    }
    if (error is NetworkException) return const NetworkFailure();
    if (error is TimeoutException) return const TimeoutFailure();
    if (error is ServerException) {
      return ServerFailure(
        message: error.message,
        statusCode: error.statusCode,
      );
    }
    if (error is NotFoundException) return const NotFoundFailure();
    if (error is ForbiddenException) return const ForbiddenFailure();
    return ServerFailure(message: e.message ?? 'Erreur inconnue');
  }

  Failure _mapGenericError(Object e) {
    return ServerFailure(message: e.toString());
  }
}