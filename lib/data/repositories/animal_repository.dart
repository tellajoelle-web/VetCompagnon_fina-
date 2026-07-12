/// Repository de gestion des animaux.
library;

import 'package:dio/dio.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/result.dart';
import '../models/animal_model.dart';
import '../models/api_response_model.dart';
import '../models/weight_record_model.dart';

/// Repository de gestion des animaux.
class AnimalRepository {
  final ApiClient _apiClient;

  AnimalRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  // =========================================================================
  // 🐾 CRUD Animaux
  // =========================================================================

  /// Liste les animaux.
  Future<Result<PaginatedResponse<AnimalModel>>> listAnimals({
    String? status,
    String? search,
    int? perPage,
    int? page,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        if (status != null) 'status': status,
        if (search != null) 'search': search,
        if (perPage != null) 'per_page': perPage,
        if (page != null) 'page': page,
      };

      final response = await _apiClient.get<Map<String, dynamic>>(
        '/animals',
        queryParameters: queryParameters.isEmpty ? null : queryParameters,
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final animals = (data['animals'] as List<dynamic>?)
          ?.map((e) => AnimalModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [];

      final pagination = PaginationMeta.fromJson(
        data['pagination'] as Map<String, dynamic>? ?? {},
      );

      return Result.success(
        PaginatedResponse(
          status: response.data?['status'] as int? ?? 200,
          message: response.data?['message'] as String? ?? '',
          data: animals,
          pagination: pagination,
        ),
      );
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Détail d'un animal.
  Future<Result<AnimalModel>> getAnimal(String id) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/animals/$id',
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(AnimalModel.fromJson(data));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Crée un animal.
  Future<Result<AnimalModel>> createAnimal(AnimalFormData data) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/animals',
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(AnimalModel.fromJson(responseData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Met à jour un animal.
  Future<Result<AnimalModel>> updateAnimal(
      String id,
      AnimalFormData data,
      ) async {
    try {
      final response = await _apiClient.patch<Map<String, dynamic>>(
        '/animals/$id',
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(AnimalModel.fromJson(responseData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Archive ou marque comme décédé un animal.
  Future<Result<void>> archiveAnimal({
    required String id,
    String action = 'archive',
  }) async {
    try {
      await _apiClient.delete(
        '/animals/$id',
        queryParameters: {'action': action},
      );
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // ⚖️ Pesées
  // =========================================================================

  /// Enregistre une pesée.
  Future<Result<WeightRecordModel>> recordWeight({
    required String animalId,
    required WeightRecordData data,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/animals/$animalId/weight',
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(WeightRecordModel.fromJson(responseData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Historique de poids.
  Future<Result<WeightHistoryModel>> getWeightHistory(
      String animalId, {
        String? from,
        String? to,
      }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/animals/$animalId/weight/history',
        queryParameters: {
          if (from != null) 'from': from,
          if (to != null) 'to': to,
        },
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(WeightHistoryModel.fromJson(data));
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
      return ValidationFailure(
        message: error.message,
        errors: error.errors,
      );
    }
    if (error is NotFoundException) {
      return const NotFoundFailure();
    }
    if (error is ForbiddenException) {
      return const ForbiddenFailure();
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