import 'package:dio/dio.dart';
import 'package:vetcompagnon/config/app_config.dart';
import 'package:vetcompagnon/core/constants/api_endpoints.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/signalement_model.dart';

class SignalementRepository {
  final Dio _dio;
  SignalementRepository(this._dio);

  String _url(String e) => '${AppConfig.baseUrl}${AppConfig.apiPrefix}$e';
  String _id(String e, String id) => e.replaceAll('{id}', id);

  // GET /clinic/signalements?status= → List<SignalementModel>
  Future<Result<List<SignalementModel>>> getSignalements({
    String? status,
  }) async {
    try {
      final qp = <String, dynamic>{};
      if (status != null && status.isNotEmpty) qp['status'] = status;
      final res = await _dio.get(
        _url(ApiEndpoints.clinicSignalements),
        queryParameters: qp.isNotEmpty ? qp : null,
      );
      final data = res.data['data'];
      final list = data is Map
          ? (data['signalements'] as List? ?? [])
          : (data as List? ?? []);
      return Result.success(
        list
            .map((e) => SignalementModel.fromJson(e as Map<String, dynamic>))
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

  // GET /signalements/{id} → SignalementModel (parse data.signalement)
  Future<Result<SignalementModel>> getSignalement(String id) async {
    try {
      final res = await _dio.get(
        _url(_id(ApiEndpoints.signalementDetail, id)),
      );
      final data = res.data['data'];
      final signalementJson = data is Map
          ? (data['signalement'] as Map<String, dynamic>? ??
              data as Map<String, dynamic>)
          : (data as Map<String, dynamic>);
      return Result.success(SignalementModel.fromJson(signalementJson));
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

  // PATCH /clinic/signalements/{id}/status {status} → void
  // status: IN_PROGRESS or RESOLVED
  Future<Result<void>> updateStatus(String id, {required String status}) async {
    try {
      await _dio.patch(
        _url(_id(ApiEndpoints.updateSignalementStatus, id)),
        data: {'status': status},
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
}
