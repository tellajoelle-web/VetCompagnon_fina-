import 'package:dio/dio.dart';
import 'package:vetcompagnon/config/app_config.dart';
import 'package:vetcompagnon/core/constants/api_endpoints.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/animal_model.dart';

class DictionaryRepository {
  final Dio _dio;
  DictionaryRepository(this._dio);

  String _url(String endpoint) =>
      '${AppConfig.baseUrl}${AppConfig.apiPrefix}$endpoint';

  /// GET /dictionary/species -> List<Species>
  Future<Result<List<Species>>> getSpecies() async {
    try {
      final response = await _dio.get(_url(ApiEndpoints.species));
      final dynamic root = response.data is Map<String, dynamic>
          ? response.data['data']
          : null;
      final Map<String, dynamic> data =
          root is Map<String, dynamic> ? root : <String, dynamic>{};

      final list = (data['species'] as List<dynamic>? ?? [])
          .map((e) => Species.fromJson(e as Map<String, dynamic>))
          .toList();

      return Result.success(list);
    } on DioException catch (e) {
      return Result.failure(_extractMessage(e), e.response?.statusCode);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// GET /dictionary/breeds/{species_id} -> List<Breed>
  Future<Result<List<Breed>>> getBreeds(String speciesId) async {
    try {
      final endpoint =
          ApiEndpoints.breeds.replaceAll('{species_id}', speciesId);
      final response = await _dio.get(_url(endpoint));
      final dynamic root = response.data is Map<String, dynamic>
          ? response.data['data']
          : null;
      final Map<String, dynamic> data =
          root is Map<String, dynamic> ? root : <String, dynamic>{};

      final list = (data['breeds'] as List<dynamic>? ?? [])
          .map((e) => Breed.fromJson(e as Map<String, dynamic>))
          .toList();

      return Result.success(list);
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
