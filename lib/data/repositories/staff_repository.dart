import 'package:dio/dio.dart';
import 'package:vetcompagnon/config/app_config.dart';
import 'package:vetcompagnon/core/constants/api_endpoints.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/staff_model.dart';

class StaffRepository {
  final Dio _dio;
  StaffRepository(this._dio);

  String _url(String endpoint) =>
      '${AppConfig.baseUrl}${AppConfig.apiPrefix}$endpoint';

  String _resolve(String endpoint, String id) =>
      endpoint.replaceAll('{id}', id);

  /// GET /clinic/staff?status= -> List<StaffModel>
  Future<Result<List<StaffModel>>> getStaff({String? status}) async {
    try {
      final query = <String, dynamic>{};
      if (status != null && status.isNotEmpty) query['status'] = status;

      final response = await _dio.get(
        _url(ApiEndpoints.listStaff),
        queryParameters: query,
      );

      final dynamic root = response.data is Map<String, dynamic>
          ? response.data['data']
          : null;
      final Map<String, dynamic> data =
          root is Map<String, dynamic> ? root : <String, dynamic>{};

      final list = (data['staff'] as List<dynamic>? ?? [])
          .map((e) => StaffModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return Result.success(list);
    } on DioException catch (e) {
      return Result.failure(_extractMessage(e), e.response?.statusCode);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// POST /clinic/staff
  Future<Result<StaffModel>> inviteStaff({
    required String firstName,
    required String lastName,
    required String email,
    String? phone,
    required String role, // SELLER or SUPERVISOR
  }) async {
    try {
      final payload = <String, dynamic>{
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'role': role,
        if (phone != null) 'phone': phone,
      };

      final response =
          await _dio.post(_url(ApiEndpoints.inviteStaff), data: payload);

      final dynamic root = response.data is Map<String, dynamic>
          ? response.data['data']
          : null;
      final staffJson = (root is Map<String, dynamic>)
          ? (root['staff'] ?? root)
          : null;
      if (staffJson is! Map<String, dynamic>) {
        return Result.failure('Réponse invalide reçue du serveur.');
      }
      return Result.success(StaffModel.fromJson(staffJson));
    } on DioException catch (e) {
      return Result.failure(_extractMessage(e), e.response?.statusCode);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// DELETE /clinic/staff/{id}
  Future<Result<void>> revokeStaff(String id) async {
    try {
      await _dio.delete(_url(_resolve(ApiEndpoints.revokeStaff, id)));
      return Result.success(null);
    } on DioException catch (e) {
      return Result.failure(_extractMessage(e), e.response?.statusCode);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// PATCH /clinic/staff/{id}/reactivate
  Future<Result<StaffModel>> reactivateStaff(String id) async {
    try {
      final response = await _dio.patch(
        _url(_resolve(ApiEndpoints.reactivateStaff, id)),
      );

      final dynamic root = response.data is Map<String, dynamic>
          ? response.data['data']
          : null;
      final staffJson = (root is Map<String, dynamic>)
          ? (root['staff'] ?? root)
          : null;
      if (staffJson is! Map<String, dynamic>) {
        return Result.failure('Réponse invalide reçue du serveur.');
      }
      return Result.success(StaffModel.fromJson(staffJson));
    } on DioException catch (e) {
      return Result.failure(_extractMessage(e), e.response?.statusCode);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  String _extractMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      if (data['message'] is String) {
        return data['message'] as String;
      }
      if (data['errors'] is Map) {
        final errors = data['errors'] as Map;
        for (final value in errors.values) {
          if (value is List && value.isNotEmpty) {
            return value.first.toString();
          }
          if (value is String) return value;
        }
      }
    }
    return e.message ?? 'Une erreur est survenue';
  }
}
