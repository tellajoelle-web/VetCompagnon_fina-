/// Repository de gestion des hospitalisations.
library;

import 'package:dio/dio.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/result.dart';
import '../models/accounting_model.dart';
import '../models/hospitalization_model.dart';

/// Repository de gestion des hospitalisations.
class HospitalizationRepository {
  final ApiClient _apiClient;

  HospitalizationRepository({required ApiClient apiClient})
      : _apiClient = apiClient;

  // =========================================================================
  // 🏥 Hospitalisations VET/SUPERVISOR
  // =========================================================================

  /// Admet un animal en hospitalisation (VET/SUPERVISOR).
  Future<Result<HospitalizationModel>> admitAnimal({
    required String appointmentId,
    required HospitalizationAdmissionData data,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/appointments/$appointmentId/hospitalizations',
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final hospitalizationData =
          responseData['hospitalization'] as Map<String, dynamic>? ?? {};
      return Result.success(HospitalizationModel.fromJson(hospitalizationData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Enregistre un relevé de constantes (VET/SUPERVISOR/SELLER).
  Future<Result<HospitalizationLogModel>> recordLog({
    required String hospitalizationId,
    required HospitalizationLogData data,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/hospitalizations/$hospitalizationId/logs',
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final logData = responseData['log'] as Map<String, dynamic>? ?? {};
      return Result.success(HospitalizationLogModel.fromJson(logData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Liste les hospitalisations actives (VET/SUPERVISOR/SELLER).
  Future<Result<List<HospitalizationModel>>> listHospitalizations({
    String? status,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/hospitalizations',
        queryParameters: status != null ? {'status': status} : null,
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final hospitalizations = (data['hospitalizations'] as List<dynamic>?)
          ?.map(
            (e) =>
            HospitalizationModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [];

      return Result.success(hospitalizations);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Détail d'une hospitalisation (VET/SUPERVISOR/SELLER).
  Future<Result<HospitalizationModel>> getHospitalization(String id) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/hospitalizations/$id',
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final hospitalizationData =
          data['hospitalization'] as Map<String, dynamic>? ?? {};
      return Result.success(
        HospitalizationModel.fromJson(hospitalizationData),
      );
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Enregistre la sortie clinique (VET/SUPERVISOR).
  Future<Result<HospitalizationModel>> discharge({
    required String id,
    required HospitalizationDischargeData data,
  }) async {
    try {
      final response = await _apiClient.patch<Map<String, dynamic>>(
        '/hospitalizations/$id/discharge',
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final hospitalizationData =
          responseData['hospitalization'] as Map<String, dynamic>? ?? {};
      return Result.success(
        HospitalizationModel.fromJson(hospitalizationData),
      );
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Facture le séjour d'hospitalisation (VET/SUPERVISOR).
  ///
  /// Génère automatiquement une facture PAID.
  Future<Result<AccountingDocumentModel>> billHospitalization({
    required String id,
    required HospitalizationBillData data,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/hospitalizations/$id/bill',
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final invoiceData =
          responseData['invoice'] as Map<String, dynamic>? ?? {};
      return Result.success(AccountingDocumentModel.fromJson(invoiceData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 🏥 Hospitalisations CLIENT
  // =========================================================================

  /// Liste les hospitalisations de mes animaux (CLIENT).
  Future<Result<List<HospitalizationModel>>> listMyHospitalizations() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/me/hospitalizations',
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final hospitalizations = (data['hospitalizations'] as List<dynamic>?)
          ?.map(
            (e) =>
            HospitalizationModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [];

      return Result.success(hospitalizations);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Détail d'une hospitalisation (CLIENT — sécurisé).
  Future<Result<HospitalizationModel>> getMyHospitalization(String id) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/me/hospitalizations/$id',
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final hospitalizationData =
          data['hospitalization'] as Map<String, dynamic>? ?? {};
      return Result.success(
        HospitalizationModel.fromJson(hospitalizationData),
      );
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
      return ValidationFailure(message: error.message, errors: error.errors);
    }
    if (error is NotFoundException) return const NotFoundFailure();
    if (error is ForbiddenException) return const ForbiddenFailure();
    if (error is ServerException) {
      return ServerFailure(message: error.message, statusCode: error.statusCode);
    }
    return ServerFailure(message: e.message ?? 'Erreur inconnue');
  }

  Failure _mapGenericError(Object e) => ServerFailure(message: e.toString());
}