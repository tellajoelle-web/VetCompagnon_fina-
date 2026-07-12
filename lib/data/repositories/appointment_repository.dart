/// Repository de gestion des rendez-vous.
library;

import 'package:dio/dio.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/result.dart';
import '../models/appointment_model.dart';
import '../models/medical_record_model.dart';

/// Repository de gestion des rendez-vous.
class AppointmentRepository {
  final ApiClient _apiClient;

  AppointmentRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  // =========================================================================
  // 📅 CRUD Rendez-vous
  // =========================================================================

  /// Crée un rendez-vous (VET/SUPERVISOR).
  Future<Result<AppointmentModel>> createAppointment(
      AppointmentFormData data,
      ) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/appointments',
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final appointmentData =
          responseData['appointment'] as Map<String, dynamic>? ?? {};
      return Result.success(AppointmentModel.fromJson(appointmentData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Modifie un rendez-vous (VET/SUPERVISOR).
  Future<Result<AppointmentModel>> updateAppointment(
      String id,
      AppointmentUpdateData data,
      ) async {
    try {
      final response = await _apiClient.patch<Map<String, dynamic>>(
        '/appointments/$id',
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final appointmentData =
          responseData['appointment'] as Map<String, dynamic>? ?? {};
      return Result.success(AppointmentModel.fromJson(appointmentData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Annule un rendez-vous (VET/SUPERVISOR).
  Future<Result<void>> cancelAppointment({
    required String id,
    required String cancelReason,
  }) async {
    try {
      await _apiClient.patch(
        '/appointments/$id/cancel',
        data: {'cancel_reason': cancelReason},
      );
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Clôture un rendez-vous (VET/SUPERVISOR).
  Future<Result<void>> completeAppointment(String id) async {
    try {
      await _apiClient.patch('/appointments/$id/complete');
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Démarre un rendez-vous (VET/SUPERVISOR).
  ///
  /// Retourne le RDV mis à jour + la liste des actes médicaux initialisés.
  Future<Result<AppointmentStartResponse>> startAppointment(String id) async {
    try {
      final response = await _apiClient.patch<Map<String, dynamic>>(
        '/appointments/$id/start',
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(AppointmentStartResponse.fromJson(data));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Liste les rendez-vous de la clinique (VET/SUPERVISOR).
  Future<Result<List<AppointmentModel>>> listAppointments({
    String? startDate,
    String? endDate,
    String? status,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/appointments',
        queryParameters: {
          if (startDate != null) 'start_date': startDate,
          if (endDate != null) 'end_date': endDate,
          if (status != null) 'status': status,
        },
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final appointments = (data['appointments'] as List<dynamic>?)
          ?.map(
            (e) => AppointmentModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [];

      return Result.success(appointments);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Détail d'un rendez-vous.
  Future<Result<AppointmentModel>> getAppointment(String id) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/appointments/$id',
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final appointmentData =
          data['appointment'] as Map<String, dynamic>? ?? {};
      return Result.success(AppointmentModel.fromJson(appointmentData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Mes rendez-vous (CLIENT) — à venir et passés.
  Future<Result<MyAppointmentsModel>> getMyAppointments() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/me/appointments',
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(MyAppointmentsModel.fromJson(data));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Résumé consolidé d'un rendez-vous (BFF).
  Future<Result<AppointmentSummaryFullModel>> getAppointmentSummary(
      String id,
      ) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/appointments/$id/summary',
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(AppointmentSummaryFullModel.fromJson(data));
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

/// Réponse du démarrage d'un rendez-vous.
class AppointmentStartResponse {
  final AppointmentModel appointment;
  final List<MedicalActSummaryModel> medicalActs;

  const AppointmentStartResponse({
    required this.appointment,
    required this.medicalActs,
  });

  factory AppointmentStartResponse.fromJson(Map<String, dynamic> json) {
    return AppointmentStartResponse(
      appointment: AppointmentModel.fromJson(
        json['appointment'] as Map<String, dynamic>,
      ),
      medicalActs: (json['medical_acts'] as List<dynamic>?)
          ?.map(
            (e) => MedicalActSummaryModel.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList() ??
          [],
    );
  }
}