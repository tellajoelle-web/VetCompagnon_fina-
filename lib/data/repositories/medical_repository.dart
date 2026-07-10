import 'package:dio/dio.dart';

import 'package:vetcompagnon/config/app_config.dart';
import 'package:vetcompagnon/core/constants/api_endpoints.dart';
import 'package:vetcompagnon/core/utils/result.dart';

/// Repository des actes médicaux : consultation, rapports (9 types),
/// traitements, pièces jointes et délivrance d'ordonnance.
class MedicalRepository {
  final Dio _dio;
  MedicalRepository(this._dio);

  String _url(String e) => '${AppConfig.baseUrl}${AppConfig.apiPrefix}$e';
  String _id(String e, String id) => e.replaceAll('{id}', id);

  String _msg(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) return data['message'];
    return e.message ?? fallback;
  }

  // ─── Consultations ──────────────────────────────────────────────────────

  /// POST /consultations — Crée une consultation directe.
  Future<Result<Map<String, dynamic>>> createConsultation({
    required String animalId,
    String? appointmentId,
    double? weight,
    int? heartRate,
    int? respiratoryRate,
    double? temperature,
    String? mucousMembranes,
    String? generalState,
    String? ownerComplaint,
    String? symptoms,
    String? suspicion,
    String? exams,
    String? diagnosis,
    String? evolution,
    String? notes,
  }) async {
    try {
      final res = await _dio.post(_url(ApiEndpoints.consultations), data: {
        'animal_id': animalId,
        if (appointmentId != null) 'appointment_id': appointmentId,
        if (weight != null) 'weight': weight,
        if (heartRate != null) 'heart_rate': heartRate,
        if (respiratoryRate != null) 'respiratory_rate': respiratoryRate,
        if (temperature != null) 'temperature': temperature,
        if (mucousMembranes != null) 'mucous_membranes': mucousMembranes,
        if (generalState != null) 'general_state': generalState,
        if (ownerComplaint != null) 'owner_complaint': ownerComplaint,
        if (symptoms != null) 'symptoms': symptoms,
        if (suspicion != null) 'suspicion': suspicion,
        if (exams != null) 'exams': exams,
        if (diagnosis != null) 'diagnosis': diagnosis,
        if (evolution != null) 'evolution': evolution,
        if (notes != null) 'notes': notes,
      });
      return Result.success(_extractData(res));
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur création consultation'), e.response?.statusCode);
    } catch (e) {
      return Result.failure('Erreur: $e');
    }
  }

  /// GET /consultations/{id} — Détail d'une consultation.
  Future<Result<Map<String, dynamic>>> getConsultation(String id) async {
    try {
      final res = await _dio.get(_url(_id(ApiEndpoints.consultationDetail, id)));
      return Result.success(_extractData(res));
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur'), e.response?.statusCode);
    }
  }

  /// POST /consultations/{id}/treatments — Ajoute des traitements.
  Future<Result<Map<String, dynamic>>> addTreatments(
    String consultationId,
    List<Map<String, dynamic>> treatments,
  ) async {
    try {
      final res = await _dio.post(
        _url(_id(ApiEndpoints.consultationTreatments, consultationId)),
        data: {'treatments': treatments},
      );
      return Result.success(_extractData(res));
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur'), e.response?.statusCode);
    }
  }

  // ─── Rapports d'actes médicaux (agenda) ──────────────────────────────────

  /// POST /medical-acts/{id}/report — Enregistre le rapport d'un acte.
  ///
  /// [reportData] contient les données spécifiques au type d'acte.
  /// [nextVaccinationDatetime] et [reminderHours] pour la vaccination.
  Future<Result<Map<String, dynamic>>> saveMedicalReport(
    String medicalActId, {
    double? weight,
    double? temperature,
    String? notes,
    double? billingPrice,
    double? billingTaxRate,
    required Map<String, dynamic> reportData,
    String? nextVaccinationDatetime,
    List<int>? reminderHours,
  }) async {
    try {
      final body = <String, dynamic>{
        'report_data': reportData,
        if (weight != null) 'weight': weight,
        if (temperature != null) 'temperature': temperature,
        if (notes != null) 'notes': notes,
        if (billingPrice != null) 'billing_price': billingPrice,
        if (billingTaxRate != null) 'billing_tax_rate': billingTaxRate,
        if (nextVaccinationDatetime != null)
          'next_vaccination_datetime': nextVaccinationDatetime,
        if (reminderHours != null) 'reminder_hours': reminderHours,
      };
      final res = await _dio.post(
        _url(_id(ApiEndpoints.medicalActReport, medicalActId)),
        data: body,
      );
      return Result.success(_extractData(res));
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur enregistrement rapport'), e.response?.statusCode);
    } catch (e) {
      return Result.failure('Erreur: $e');
    }
  }

  /// DELETE /medical-acts/{id} — Supprime un acte médical.
  Future<Result<void>> deleteMedicalAct(String id) async {
    try {
      await _dio.delete(_url(_id(ApiEndpoints.deleteMedicalAct, id)));
      return Result.success(null);
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur suppression'), e.response?.statusCode);
    }
  }

  // ─── Pièces jointes médicales ────────────────────────────────────────────

  /// POST /medical-reports/{id}/attachments — Ajoute une pièce jointe.
  Future<Result<Map<String, dynamic>>> addAttachment(
    String reportId, {
    required String filePath,
    String? category,
    String? description,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
        if (category != null) 'category': category,
        if (description != null) 'description': description,
      });
      final res = await _dio.post(
        _url(_id(ApiEndpoints.medicalReportAttachments, reportId)),
        data: formData,
      );
      return Result.success(_extractData(res));
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur upload'), e.response?.statusCode);
    }
  }

  // ─── Délivrance d'ordonnance ─────────────────────────────────────────────

  /// POST /prescriptions/{id}/dispense — Délivre une ordonnance.
  Future<Result<Map<String, dynamic>>> dispensePrescription(
    String prescriptionId,
    List<Map<String, dynamic>> items,
  ) async {
    try {
      final res = await _dio.post(
        _url(_id(ApiEndpoints.dispensePrescription, prescriptionId)),
        data: {'items': items},
      );
      return Result.success(_extractData(res));
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur délivrance'), e.response?.statusCode);
    }
  }

  Map<String, dynamic> _extractData(Response res) {
    if (res.data is Map) {
      final raw = res.data['data'];
      if (raw is Map<String, dynamic>) return raw;
      if (raw is Map) return Map<String, dynamic>.from(raw);
      if (res.data['data'] != null) return {'data': res.data['data']};
    }
    return <String, dynamic>{};
  }
}
