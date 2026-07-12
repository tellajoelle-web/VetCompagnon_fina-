/// Repository de gestion du staff clinique.
library;

import 'package:dio/dio.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/result.dart';
import '../models/staff_model.dart';
import '../models/user_model.dart';

/// Repository de gestion du staff.
class StaffRepository {
  final ApiClient _apiClient;

  StaffRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  // =========================================================================
  // 👥 Staff
  // =========================================================================

  /// Liste le staff de la clinique.
  Future<Result<List<StaffModel>>> listStaff({String? status}) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/clinic/staff',
        queryParameters: status != null ? {'status': status} : null,
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final staff = (data['staff'] as List<dynamic>?)
          ?.map((e) => StaffModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [];

      return Result.success(staff);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Invite un membre du staff.
  Future<Result<StaffModel>> inviteStaff(StaffInviteData data) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/clinic/staff',
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final staffData = responseData['staff'] as Map<String, dynamic>? ?? {};
      return Result.success(StaffModel.fromJson(staffData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Révoque un membre du staff.
  Future<Result<void>> revokeStaff(String staffId) async {
    try {
      await _apiClient.delete('/clinic/staff/$staffId');
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Réactive un membre du staff.
  Future<Result<StaffModel>> reactivateStaff(String staffId) async {
    try {
      final response = await _apiClient.patch<Map<String, dynamic>>(
        '/clinic/staff/$staffId/reactivate',
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final staffData = data['staff'] as Map<String, dynamic>? ?? {};
      return Result.success(StaffModel.fromJson(staffData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 👤 Clients fictifs
  // =========================================================================

  /// Crée un client fictif (non abonné).
  Future<Result<UserModel>> createFictiveClient({
    required String firstName,
    required String lastName,
    required String email,
    String? phone,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/clinic/clients/fictive',
        data: {
          'first_name': firstName,
          'last_name': lastName,
          'email': email,
          if (phone != null) 'phone': phone,
        },
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(UserModel.fromJson(data));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 🛠️ Helpers
  // =========================================================================

  Failure _mapDioError(DioException e) {
    final error = e.error;
    if (error is ValidationException) {
      return ValidationFailure(
        message: error.message,
        errors: error.errors,
      );
    }
    if (error is NotFoundException) {
      return const NotFoundFailure();
    }
    if (error is ForbiddenException) {
      return const ForbiddenFailure();
    }
    if (error is ServerException) {
      return ServerFailure(
        message: error.message,
        statusCode: error.statusCode,
      );
    }
    return ServerFailure(message: e.message ?? 'Erreur inconnue');
  }

  Failure _mapGenericError(Object e) {
    return ServerFailure(message: e.toString());
  }
}