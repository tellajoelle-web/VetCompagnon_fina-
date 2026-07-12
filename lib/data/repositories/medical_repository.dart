/// Repository de gestion des dossiers médicaux et actes médicaux.
library;

import 'dart:io';

import 'package:dio/dio.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/result.dart';
import '../models/medical_record_model.dart';

/// Repository de gestion des dossiers médicaux.
class MedicalRepository {
  final ApiClient _apiClient;

  MedicalRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  // =========================================================================
  // 📋 Dossier médical
  // =========================================================================

  /// Récupère le dossier médical complet d'un animal.
  Future<Result<MedicalRecordModel>> getMedicalRecords(String animalId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/animals/$animalId/medical-records',
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(MedicalRecordModel.fromJson(data));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 🩺 Consultations directes
  // =========================================================================

  /// Crée une consultation directe (VET/SUPERVISOR).
  Future<Result<MedicalActModel>> createConsultation(
      ConsultationFormData data,
      ) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/consultations',
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(MedicalActModel.fromJson(responseData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Détail d'une consultation.
  Future<Result<MedicalActModel>> getConsultation(String id) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/consultations/$id',
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(MedicalActModel.fromJson(data));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Ajoute des traitements à une consultation.
  Future<Result<List<PrescribedMedicationModel>>> addTreatments({
    required String consultationId,
    required List<TreatmentFormData> treatments,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/consultations/$consultationId/treatments',
        data: {
          'treatments': treatments.map((t) => t.toJson()).toList(),
        },
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final treatmentsData = (data['treatments'] as List<dynamic>?)
          ?.map(
            (e) => PrescribedMedicationModel.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList() ??
          [];

      return Result.success(treatmentsData);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 📝 Actes médicaux (agenda)
  // =========================================================================

  /// Enregistre le rapport d'un acte médical (VET/SUPERVISOR).
  Future<Result<MedicalActCompletionResponse>> submitMedicalActReport({
    required String actId,
    required MedicalActReportFormData data,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/medical-acts/$actId/report',
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(
        MedicalActCompletionResponse.fromJson(responseData),
      );
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Supprime un acte médical (VET/SUPERVISOR).
  Future<Result<void>> deleteMedicalAct(String actId) async {
    try {
      await _apiClient.delete('/medical-acts/$actId');
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 💊 Prescriptions
  // =========================================================================

  /// Délivre une ordonnance (VET/SUPERVISOR/SELLER).
  Future<Result<PrescriptionDispenseResponse>> dispensePrescription({
    required String prescriptionId,
    required DispenseFormData data,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/prescriptions/$prescriptionId/dispense',
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(
        PrescriptionDispenseResponse.fromJson(responseData),
      );
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 📁 Pièces jointes médicales
  // =========================================================================

  /// Ajoute une pièce jointe à un rapport médical.
  Future<Result<MedicalAttachmentModel>> uploadAttachment({
    required String reportId,
    required File file,
    String? category,
    String? description,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: file.uri.pathSegments.last,
        ),
        if (category != null) 'category': category,
        if (description != null) 'description': description,
      });

      final response = await _apiClient.upload<Map<String, dynamic>>(
        '/medical-reports/$reportId/attachments',
        formData: formData,
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(MedicalAttachmentModel.fromJson(data));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Supprime une pièce jointe médicale.
  Future<Result<void>> deleteAttachment(String attachmentId) async {
    try {
      await _apiClient.delete('/medical-attachments/$attachmentId');
      return const Result.success(null);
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

/// Réponse de la complétion d'un acte médical.
class MedicalActCompletionResponse {
  final String medicalActId;
  final String status;
  final DateTime? endedAt;
  final Map<String, dynamic>? appointment;

  const MedicalActCompletionResponse({
    required this.medicalActId,
    required this.status,
    this.endedAt,
    this.appointment,
  });

  factory MedicalActCompletionResponse.fromJson(Map<String, dynamic> json) {
    return MedicalActCompletionResponse(
      medicalActId: json['medical_act_id'] as String? ?? '',
      status: json['status'] as String? ?? 'COMPLETED',
      endedAt: json['ended_at'] != null
          ? DateTime.tryParse(json['ended_at'] as String)
          : null,
      appointment: json['appointment'] as Map<String, dynamic>?,
    );
  }
}

/// Réponse de la délivrance d'une ordonnance.
class PrescriptionDispenseResponse {
  final String prescriptionId;
  final bool delivered;
  final List<PrescribedMedicationModel> medications;

  const PrescriptionDispenseResponse({
    required this.prescriptionId,
    required this.delivered,
    required this.medications,
  });

  factory PrescriptionDispenseResponse.fromJson(Map<String, dynamic> json) {
    return PrescriptionDispenseResponse(
      prescriptionId: json['prescription_id'] as String? ?? '',
      delivered: json['delivered'] as bool? ?? false,
      medications: (json['medications'] as List<dynamic>?)
          ?.map(
            (e) => PrescribedMedicationModel.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList() ??
          [],
    );
  }
}