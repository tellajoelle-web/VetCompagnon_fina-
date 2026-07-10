import 'package:dio/dio.dart';

import 'package:vetcompagnon/config/app_config.dart';
import 'package:vetcompagnon/core/constants/api_endpoints.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/hospitalization_model.dart';

class HospitalizationRepository {
  final Dio _dio;
  HospitalizationRepository(this._dio);

  String _url(String e) => '${AppConfig.baseUrl}${AppConfig.apiPrefix}$e';
  String _id(String e, String id) => e.replaceAll('{id}', id);

  String _msg(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) return data['message'];
    return e.message ?? fallback;
  }

  /// GET /hospitalizations?status= — Dashboard des hospitalisés actifs.
  Future<Result<List<HospitalizationModel>>> getHospitalizations({String? status}) async {
    try {
      final qp = <String, dynamic>{};
      if (status != null) qp['status'] = status;
      final res = await _dio.get(_url(ApiEndpoints.hospitalizations), queryParameters: qp.isNotEmpty ? qp : null);
      final data = res.data['data'];
      final list = data is Map ? (data['hospitalizations'] as List? ?? []) : (data as List? ?? []);
      return Result.success(list.map((e) => HospitalizationModel.fromJson(e as Map<String, dynamic>)).toList());
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur'), e.response?.statusCode);
    }
  }

  /// GET /hospitalizations/{id} — Détail avec logs.
  Future<Result<HospitalizationModel>> getHospitalization(String id) async {
    try {
      final res = await _dio.get(_url(_id(ApiEndpoints.hospitalizationDetail, id)));
      final data = res.data['data'];
      final hosp = data is Map ? data['hospitalization'] ?? data : data;
      return Result.success(HospitalizationModel.fromJson(hosp as Map<String, dynamic>));
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur'), e.response?.statusCode);
    }
  }

  /// POST /appointments/{appointmentId}/hospitalizations — Admet un animal.
  Future<Result<Map<String, dynamic>>> admitAnimal({
    required String appointmentId,
    required String admissionReason,
    required String cageNumber,
    String? responsibleVetId,
  }) async {
    try {
      final endpoint = ApiEndpoints.admitAnimal.replaceAll('{appointmentId}', appointmentId);
      final res = await _dio.post(_url(endpoint), data: {
        'admission_reason': admissionReason,
        'cage_number': cageNumber,
        if (responsibleVetId != null) 'responsible_vet_id': responsibleVetId,
      });
      final data = res.data['data'];
      return Result.success(data is Map ? Map<String, dynamic>.from(data) : {});
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur admission'), e.response?.statusCode);
    }
  }

  /// POST /hospitalizations/{id}/logs — Ajoute un relevé de constantes.
  Future<Result<Map<String, dynamic>>> addLog(String id, {
    double? weight, double? temperature, int? heartRate, int? respiratoryRate,
    String? appetite, String? behavior, String? urination, String? defecation,
    String? treatmentsGiven, String? observations,
  }) async {
    try {
      final res = await _dio.post(_url('${_id(ApiEndpoints.hospitalizationDetail, id)}/logs'), data: {
        if (weight != null) 'weight': weight,
        if (temperature != null) 'temperature': temperature,
        if (heartRate != null) 'heart_rate': heartRate,
        if (respiratoryRate != null) 'respiratory_rate': respiratoryRate,
        if (appetite != null) 'appetite': appetite,
        if (behavior != null) 'behavior': behavior,
        if (urination != null) 'urination': urination,
        if (defecation != null) 'defecation': defecation,
        if (treatmentsGiven != null) 'treatments_given': treatmentsGiven,
        if (observations != null) 'observations': observations,
      });
      final data = res.data['data'];
      return Result.success(data is Map ? Map<String, dynamic>.from(data) : {});
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur log'), e.response?.statusCode);
    }
  }

  /// PATCH /hospitalizations/{id}/discharge — Sortie clinique.
  Future<Result<Map<String, dynamic>>> discharge(String id, {
    required String dischargeSummary,
    required String dischargeInstructions,
  }) async {
    try {
      final res = await _dio.patch(_url('${_id(ApiEndpoints.hospitalizationDetail, id)}/discharge'), data: {
        'status': 'DISCHARGED',
        'discharge_summary': dischargeSummary,
        'discharge_instructions': dischargeInstructions,
      });
      final data = res.data['data'];
      return Result.success(data is Map ? Map<String, dynamic>.from(data) : {});
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur sortie'), e.response?.statusCode);
    }
  }

  /// POST /hospitalizations/{id}/bill — Facture le séjour.
  Future<Result<Map<String, dynamic>>> billStay(String id, {
    required double pricePerNight,
    required double treatmentCharges,
    String paymentMethod = 'CASH',
    String? notes,
  }) async {
    try {
      final res = await _dio.post(_url('${_id(ApiEndpoints.hospitalizationDetail, id)}/bill'), data: {
        'price_per_night': pricePerNight,
        'treatment_charges': treatmentCharges,
        'payment_method': paymentMethod,
        if (notes != null) 'notes': notes,
      });
      final data = res.data['data'];
      return Result.success(data is Map ? Map<String, dynamic>.from(data) : {});
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur facturation'), e.response?.statusCode);
    }
  }
}
