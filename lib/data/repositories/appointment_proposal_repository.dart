import 'package:dio/dio.dart';
import 'package:vetcompagnon/config/app_config.dart';
import 'package:vetcompagnon/core/constants/api_endpoints.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/appointment_proposal_model.dart';

class AppointmentProposalRepository {
  final Dio _dio;
  AppointmentProposalRepository(this._dio);

  String _url(String e) => '${AppConfig.baseUrl}${AppConfig.apiPrefix}$e';
  String _id(String e, String id) => e.replaceAll('{id}', id);

  // GET /clinic/appointment-proposals?status= → List<AppointmentProposal>
  Future<Result<List<AppointmentProposal>>> getProposals({
    String? status,
  }) async {
    try {
      final qp = <String, dynamic>{};
      if (status != null && status.isNotEmpty) qp['status'] = status;
      final res = await _dio.get(
        _url(ApiEndpoints.clinicProposals),
        queryParameters: qp.isNotEmpty ? qp : null,
      );
      final data = res.data['data'];
      final list = data is Map
          ? (data['appointment_proposals'] as List? ??
              data['proposals'] as List? ??
              [])
          : (data as List? ?? []);
      return Result.success(
        list
            .map((e) => AppointmentProposal.fromJson(e as Map<String, dynamic>))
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

  // PATCH /clinic/appointment-proposals/{id}/respond {action, new_date?} → Map
  // action: ACCEPT or RESCHEDULE
  Future<Result<Map<String, dynamic>>> respondToProposal(
    String id, {
    required String action,
    String? newDate,
  }) async {
    try {
      final body = <String, dynamic>{'action': action};
      if (newDate != null && newDate.isNotEmpty) body['new_date'] = newDate;
      final res = await _dio.patch(
        _url(_id(ApiEndpoints.respondProposal, id)),
        data: body,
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
