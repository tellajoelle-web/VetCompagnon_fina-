/// Repository des dictionnaires (espèces, races).
library;

import 'package:dio/dio.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/result.dart';
import '../models/animal_model.dart';

/// Repository des dictionnaires.
class DictionaryRepository {
  final ApiClient _apiClient;

  DictionaryRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Liste toutes les espèces.
  Future<Result<List<SpeciesModel>>> getSpecies() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/dictionary/species',
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final species = (data['species'] as List<dynamic>?)
          ?.map((e) => SpeciesModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [];

      return Result.success(species);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Liste les races d'une espèce.
  Future<Result<List<BreedModel>>> getBreeds(String speciesId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/dictionary/breeds/$speciesId',
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final breeds = (data['breeds'] as List<dynamic>?)
          ?.map((e) => BreedModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [];

      return Result.success(breeds);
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
    if (error is NotFoundException) {
      return const NotFoundFailure();
    }
    if (error is ServerException) {
      return ServerFailure(
        message: error.message,
        statusCode: error.statusCode,
      );
    }
    return ServerFailure(message: e.message ?? 'Erreur inconnue');
  }

  Failure _mapGenericError(Object e) {
    return ServerFailure(message: e.toString());
  }
}