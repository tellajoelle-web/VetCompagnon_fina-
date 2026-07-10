import 'dart:io';

import 'package:dio/dio.dart';
import 'package:vetcompagnon/config/app_config.dart';
import 'package:vetcompagnon/core/constants/api_endpoints.dart';
import 'package:vetcompagnon/core/storage/secure_storage_service.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/user_model.dart';

/// Repository responsible for all authentication-related HTTP calls.
class AuthRepository {
  AuthRepository(this._dio, this._storage);

  final Dio _dio;
  final SecureStorageService _storage;

  /// Builds a full URL from an endpoint path.
  String _url(String endpoint) =>
      '${AppConfig.baseUrl}${AppConfig.apiPrefix}$endpoint';

  // ─── Auth ────────────────────────────────────────────────────────────────

  /// POST /auth/login
  Future<Result<Map<String, dynamic>>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        _url(ApiEndpoints.login),
        data: {'email': email, 'password': password},
      );

      final body = response.data ?? <String, dynamic>{};
      final data = (body['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      return Result.success(data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;

      // Partial success: 400 with a `missing` field
      if (status == 400) {
        final body = e.response?.data;
        if (body is Map<String, dynamic> && body['missing'] != null) {
          final data = (body['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
          data['missing'] = body['missing'];

          // FIX: Si c'est du onboarding_info, les tokens sont à la racine de la réponse !
          if (body['missing'] == 'onboarding_info') {
            data['access_token'] = body['access_token'];
            data['refresh_token'] = body['refresh_token'];
            data['expires_in'] = body['expires_in'];
          }

          return Result.success(data);
        }
      }
      return _failureFromDio(e);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// POST /auth/google (AJOUT MANQUANT)
  Future<Result<Map<String, dynamic>>> loginWithGoogle({
    required String idToken,
    String? role,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        _url(ApiEndpoints.googleLogin), // Assure-toi d'ajouter cette route dans api_endpoints.dart
        data: {
          'id_token': idToken,
          if (role != null) 'role': role,
        },
      );

      final body = response.data ?? <String, dynamic>{};
      final data = (body['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};

      if (body['missing'] != null) {
        data['missing'] = body['missing'];
        if (body['missing'] == 'onboarding_info') {
          data['access_token'] = body['access_token'];
          data['refresh_token'] = body['refresh_token'];
          data['expires_in'] = body['expires_in'];
        }
      }
      return Result.success(data);
    } on DioException catch (e) {
      return _failureFromDio(e);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// POST /auth/register
  Future<Result<Map<String, dynamic>>> register({
    required String email,
    required String password,
    required String passwordConfirmation,
    required String role,
    String? firstName,
    String? lastName,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        _url(ApiEndpoints.register),
        data: {
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
          'role': role,
          if (firstName != null) 'first_name': firstName,
          if (lastName != null) 'last_name': lastName,
        },
      );

      final body = response.data ?? <String, dynamic>{};
      final data = (body['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      return Result.success(data);
    } on DioException catch (e) {
      return _failureFromDio(e);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// POST /auth/verify-email
  Future<Result<Map<String, dynamic>>> verifyEmail({
    required String userId,
    required String code,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        _url(ApiEndpoints.verifyEmail),
        data: {'user_id': userId, 'code': code},
      );

      final body = response.data ?? <String, dynamic>{};
      // FIX: L'API renvoie les tokens, user et next_step à la racine, pas dans 'data'
      final data = <String, dynamic>{
        'access_token': body['access_token'],
        'refresh_token': body['refresh_token'],
        'expires_in': body['expires_in'],
        'user': body['user'],
        'next_step': body['next_step'],
      };
      return Result.success(data);
    } on DioException catch (e) {
      return _failureFromDio(e);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// POST /auth/resend-verification
  Future<Result<void>> resendVerification({required String userId}) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        _url(ApiEndpoints.resendVerification),
        data: {'user_id': userId},
      );
      return Result<void>.success(null);
    } on DioException catch (e) {
      return _failureFromDio(e);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// POST /auth/logout
  Future<Result<void>> logout({required String refreshToken}) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        _url(ApiEndpoints.logout),
        data: {'refresh_token': refreshToken},
      );
      return Result<void>.success(null);
    } on DioException catch (e) {
      return _failureFromDio(e);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// POST /auth/refresh
  Future<Result<Map<String, dynamic>?>> refreshToken(String refreshToken) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        _url(ApiEndpoints.refresh),
        data: {'refresh_token': refreshToken},
      );

      final body = response.data ?? <String, dynamic>{};
      final data = body['data'] as Map<String, dynamic>?;
      return Result.success(data);
    } on DioException catch (e) {
      return _failureFromDio(e);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// POST /auth/forgot-password
  Future<Result<void>> forgotPassword({required String email}) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        _url(ApiEndpoints.forgotPassword),
        data: {'email': email},
      );
      return Result<void>.success(null);
    } on DioException catch (e) {
      return _failureFromDio(e);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// POST /auth/reset-password
  Future<Result<void>> resetPassword({
    required String token,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        _url(ApiEndpoints.resetPassword),
        data: {
          'token': token,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );
      return Result<void>.success(null);
    } on DioException catch (e) {
      return _failureFromDio(e);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  // ─── Onboarding (AJOUTS MANQUANTS) ──────────────────────────────────────

  /// POST /onboarding/clinic (Pour le rôle VET)
  Future<Result<Map<String, dynamic>>> submitClinicOnboarding({
    required String clinicName,
    required String address,
    required String country,
    required String phone,
    required double gpsLat,
    required double gpsLng,
    List<String>? openingHours,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        _url(ApiEndpoints.onboardingClinic), // À ajouter dans api_endpoints.dart
        data: {
          'clinic_name': clinicName,
          'address': address,
          'country': country,
          'phone': phone,
          'gps_lat': gpsLat,
          'gps_lng': gpsLng,
          if (openingHours != null) 'opening_hours': openingHours,
        },
      );

      final body = response.data ?? <String, dynamic>{};
      final data = (body['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      return Result.success(data);
    } on DioException catch (e) {
      return _failureFromDio(e);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// POST /onboarding/supplier (Pour le rôle SUPPLIER)
  Future<Result<Map<String, dynamic>>> submitSupplierOnboarding({
    required String companyName,
    required String country,
    String? description,
    String? address,
    String? coverageRegion,
    String? phone,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        _url(ApiEndpoints.onboardingSupplier), // À ajouter dans api_endpoints.dart
        data: {
          'company_name': companyName,
          'country': country,
          if (description != null) 'description': description,
          if (address != null) 'address': address,
          if (coverageRegion != null) 'coverage_region': coverageRegion,
          if (phone != null) 'phone': phone,
        },
      );

      final body = response.data ?? <String, dynamic>{};
      final data = (body['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      return Result.success(data);
    } on DioException catch (e) {
      return _failureFromDio(e);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  // ─── Profile ─────────────────────────────────────────────────────────────

  /// GET /me
  Future<Result<Map<String, dynamic>>> getProfile() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        _url(ApiEndpoints.profile),
      );

      final body = response.data ?? <String, dynamic>{};
      final data = (body['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      return Result.success(data);
    } on DioException catch (e) {
      return _failureFromDio(e);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// PATCH /me
  Future<Result<UserModel>> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? photoPath,
  }) async {
    try {
      final Response<Map<String, dynamic>> response;

      if (photoPath != null) {
        final formData = FormData.fromMap({
          '_method': 'PATCH',
          if (firstName != null) 'first_name': firstName,
          if (lastName != null) 'last_name': lastName,
          if (phone != null) 'phone': phone,
          'photo': await MultipartFile.fromFile(
            photoPath,
            filename: photoPath.split(Platform.pathSeparator).last,
          ),
        });

        response = await _dio.post<Map<String, dynamic>>(
          _url(ApiEndpoints.updateProfile),
          data: formData,
        );
      } else {
        response = await _dio.patch<Map<String, dynamic>>(
          _url(ApiEndpoints.updateProfile),
          data: {
            if (firstName != null) 'first_name': firstName,
            if (lastName != null) 'last_name': lastName,
            if (phone != null) 'phone': phone,
          },
        );
      }

      final body = response.data ?? <String, dynamic>{};
      final data = (body['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      return Result.success(UserModel.fromJson(data));
    } on DioException catch (e) {
      return _failureFromDio(e);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// PATCH /me/password
  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    try {
      await _dio.patch<Map<String, dynamic>>(
        _url(ApiEndpoints.changePassword),
        data: {
          'old_password': oldPassword,
          'new_password': newPassword,
          'new_password_confirmation': newPasswordConfirmation,
        },
      );
      return Result<void>.success(null);
    } on DioException catch (e) {
      return _failureFromDio(e);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  // ─── PIN ─────────────────────────────────────────────────────────────────

  /// POST /me/pin/setup
  Future<Result<void>> setupPin({
    required String pinCode,
    required String pinCodeConfirmation,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        _url(ApiEndpoints.setupPin),
        data: {
          'pin_code': pinCode,
          'pin_code_confirmation': pinCodeConfirmation,
        },
      );
      return Result<void>.success(null);
    } on DioException catch (e) {
      return _failureFromDio(e);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// POST /me/pin/verify
  Future<Result<Map<String, dynamic>>> verifyPin({required String pinCode}) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        _url(ApiEndpoints.verifyPin),
        data: {'pin_code': pinCode},
      );

      final body = response.data ?? <String, dynamic>{};
      final data = (body['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      return Result.success(data);
    } on DioException catch (e) {
      return _failureFromDio(e);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  // ─── Error helpers ───────────────────────────────────────────────────────

  Result<T> _failureFromDio<T>(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;

    if (data is Map<String, dynamic>) {
      // FIX: Gestion spécifique des erreurs 422 (Validation)
      if (statusCode == 422 && data['errors'] != null) {
        // On transforme le map d'erreurs en string lisible pour l'UI
        final errors = data['errors'] as Map<String, dynamic>;
        final errorMessage = errors.entries
            .map((entry) => "${entry.value}")
            .join('\n');
        return Result.failure(errorMessage, statusCode);
      }

      final message = data['message'] as String? ?? _fallbackMessage(e, statusCode);
      return Result.failure(message, statusCode);
    }

    return Result.failure(_fallbackMessage(e, statusCode), statusCode);
  }

  String _fallbackMessage(DioException e, int? statusCode) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      default:
        if (statusCode != null) {
          return 'Request failed with status $statusCode.';
        }
        return e.message ?? 'An unexpected error occurred.';
    }
  }
}