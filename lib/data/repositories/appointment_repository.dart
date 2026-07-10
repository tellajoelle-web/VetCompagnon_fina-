import 'package:dio/dio.dart';
import 'package:vetcompagnon/config/app_config.dart';
import 'package:vetcompagnon/core/constants/api_endpoints.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/appointment_model.dart';

class AppointmentRepository {
  final Dio _dio;
  AppointmentRepository(this._dio);

  String _url(String e) => '${AppConfig.baseUrl}${AppConfig.apiPrefix}$e';
  String _id(String e, String id) => e.replaceAll('{id}', id);

  // GET /appointments?start_date=&end_date=&status=
  Future<Result<List<AppointmentModel>>> getAppointments({
    String? startDate,
    String? endDate,
    String? status,
  }) async {
    try {
      final qp = <String, dynamic>{};
      if (startDate != null) qp['start_date'] = startDate;
      if (endDate != null) qp['end_date'] = endDate;
      if (status != null && status.isNotEmpty) qp['status'] = status;
      final res = await _dio.get(
        _url(ApiEndpoints.appointments),
        queryParameters: qp.isNotEmpty ? qp : null,
      );
      final data = res.data['data'];
      final list = data is Map
          ? (data['appointments'] as List? ?? [])
          : (data as List? ?? []);
      return Result.success(
        list
            .map((e) => AppointmentModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      final msg = (e.response?.data is Map
              ? e.response?.data['message']
              : null) ??
          e.message ??
          'Erreur';
      return Result.failure(
        msg is String ? msg : msg.toString(),
        e.response?.statusCode,
      );
    } catch (e) {
      return Result.failure('Erreur: $e');
    }
  }

  // GET /appointments/{id} → AppointmentModel
  Future<Result<AppointmentModel>> getAppointment(String id) async {
    try {
      final res = await _dio.get(_url(_id(ApiEndpoints.appointmentDetail, id)));
      final data = res.data['data'];
      final appointmentJson = data is Map
          ? (data['appointment'] as Map<String, dynamic>? ?? data as Map<String, dynamic>)
          : (data as Map<String, dynamic>);
      return Result.success(AppointmentModel.fromJson(appointmentJson));
    } on DioException catch (e) {
      final msg = (e.response?.data is Map
              ? e.response?.data['message']
              : null) ??
          e.message ??
          'Erreur';
      return Result.failure(
        msg is String ? msg : msg.toString(),
        e.response?.statusCode,
      );
    } catch (e) {
      return Result.failure('Erreur: $e');
    }
  }

  // POST /appointments {animal_id, date, motif, type, signalement_id?} → AppointmentModel
  Future<Result<AppointmentModel>> createAppointment({
    required String animalId,
    required String date,
    required String motif,
    required String type,
    String? signalementId,
  }) async {
    try {
      final body = <String, dynamic>{
        'animal_id': animalId,
        'date': date,
        'motif': motif,
        'type': type,
      };
      if (signalementId != null && signalementId.isNotEmpty) {
        body['signalement_id'] = signalementId;
      }
      final res = await _dio.post(
        _url(ApiEndpoints.appointments),
        data: body,
      );
      final data = res.data['data'];
      final appointmentJson = data is Map
          ? (data['appointment'] as Map<String, dynamic>? ?? data as Map<String, dynamic>)
          : (data as Map<String, dynamic>);
      return Result.success(AppointmentModel.fromJson(appointmentJson));
    } on DioException catch (e) {
      final msg = (e.response?.data is Map
              ? e.response?.data['message']
              : null) ??
          e.message ??
          'Erreur';
      return Result.failure(
        msg is String ? msg : msg.toString(),
        e.response?.statusCode,
      );
    } catch (e) {
      return Result.failure('Erreur: $e');
    }
  }

  // PATCH /appointments/{id} {date?, motif?, type?} → AppointmentModel
  Future<Result<AppointmentModel>> updateAppointment(
    String id, {
    String? date,
    String? motif,
    String? type,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (date != null) body['date'] = date;
      if (motif != null) body['motif'] = motif;
      if (type != null) body['type'] = type;
      final res = await _dio.patch(
        _url(_id(ApiEndpoints.appointmentDetail, id)),
        data: body,
      );
      final data = res.data['data'];
      final appointmentJson = data is Map
          ? (data['appointment'] as Map<String, dynamic>? ?? data as Map<String, dynamic>)
          : (data as Map<String, dynamic>);
      return Result.success(AppointmentModel.fromJson(appointmentJson));
    } on DioException catch (e) {
      final msg = (e.response?.data is Map
              ? e.response?.data['message']
              : null) ??
          e.message ??
          'Erreur';
      return Result.failure(
        msg is String ? msg : msg.toString(),
        e.response?.statusCode,
      );
    } catch (e) {
      return Result.failure('Erreur: $e');
    }
  }

  // PATCH /appointments/{id}/cancel {cancel_reason} → void
  Future<Result<void>> cancelAppointment(
    String id, {
    required String cancelReason,
  }) async {
    try {
      await _dio.patch(
        _url(_id(ApiEndpoints.cancelAppointment, id)),
        data: {'cancel_reason': cancelReason},
      );
      return Result.success(null);
    } on DioException catch (e) {
      final msg = (e.response?.data is Map
              ? e.response?.data['message']
              : null) ??
          e.message ??
          'Erreur';
      return Result.failure(
        msg is String ? msg : msg.toString(),
        e.response?.statusCode,
      );
    } catch (e) {
      return Result.failure('Erreur: $e');
    }
  }

  // PATCH /appointments/{id}/complete → void
  Future<Result<void>> completeAppointment(String id) async {
    try {
      await _dio.patch(_url(_id(ApiEndpoints.completeAppointment, id)));
      return Result.success(null);
    } on DioException catch (e) {
      final msg = (e.response?.data is Map
              ? e.response?.data['message']
              : null) ??
          e.message ??
          'Erreur';
      return Result.failure(
        msg is String ? msg : msg.toString(),
        e.response?.statusCode,
      );
    } catch (e) {
      return Result.failure('Erreur: $e');
    }
  }

  // PATCH /appointments/{id}/start → Map (has appointment + medical_acts)
  Future<Result<Map<String, dynamic>>> startAppointment(String id) async {
    try {
      final res = await _dio.patch(
        _url(_id(ApiEndpoints.startAppointment, id)),
      );
      final data = res.data['data'];
      return Result.success(
        data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{},
      );
    } on DioException catch (e) {
      final msg = (e.response?.data is Map
              ? e.response?.data['message']
              : null) ??
          e.message ??
          'Erreur';
      return Result.failure(
        msg is String ? msg : msg.toString(),
        e.response?.statusCode,
      );
    } catch (e) {
      return Result.failure('Erreur: $e');
    }
  }

  // GET /appointments/{id}/summary → Map
  Future<Result<Map<String, dynamic>>> getAppointmentSummary(String id) async {
    try {
      final res = await _dio.get(
        _url(_id(ApiEndpoints.appointmentSummary, id)),
      );
      final data = res.data['data'];
      return Result.success(
        data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{},
      );
    } on DioException catch (e) {
      final msg = (e.response?.data is Map
              ? e.response?.data['message']
              : null) ??
          e.message ??
          'Erreur';
      return Result.failure(
        msg is String ? msg : msg.toString(),
        e.response?.statusCode,
      );
    } catch (e) {
      return Result.failure('Erreur: $e');
    }
  }
}
