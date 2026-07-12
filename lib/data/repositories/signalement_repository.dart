/// Repository de gestion des signalements médicaux.
library;

import 'dart:io';

import 'package:dio/dio.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/result.dart';
import '../models/signalement_model.dart';

/// Repository de gestion des signalements.
class SignalementRepository {
  final ApiClient _apiClient;

  SignalementRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  // =========================================================================
  // 🚨 Signalements Client
  // =========================================================================

  /// Envoie un signalement (CLIENT).
  ///
  /// [media] : liste de fichiers (max 5).
  Future<Result<SignalementModel>> createSignalement({
    required SignalementFormData data,
    List<File>? media,
  }) async {
    try {
      final formData = FormData.fromMap({
        'animal_id': data.animalId,
        'description': data.description,
        'urgency': data.urgency,
        if (media != null && media.isNotEmpty)
          'media': await Future.wait(
            media.map(
                  (file) => MultipartFile.fromFile(
                file.path,
                filename: file.uri.pathSegments.last,
              ),
            ),
          ),
      });

      final response = await _apiClient.upload<Map<String, dynamic>>(
        '/signalements',
        formData: formData,
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final signalementData =
          responseData['signalement'] as Map<String, dynamic>? ?? {};
      return Result.success(SignalementModel.fromJson(signalementData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Liste mes signalements (CLIENT).
  Future<Result<List<SignalementModel>>> listMySignalements() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/signalements',
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final signalements = (data['signalements'] as List<dynamic>?)
          ?.map(
            (e) => SignalementModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [];

      return Result.success(signalements);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 🚨 Signalements Clinique (VET/SUPERVISOR)
  // =========================================================================

  /// Liste les signalements reçus (VET/SUPERVISOR).
  Future<Result<List<SignalementModel>>> listClinicSignalements({
    String? status,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/clinic/signalements',
        queryParameters: status != null ? {'status': status} : null,
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final signalements = (data['signalements'] as List<dynamic>?)
          ?.map(
            (e) => SignalementModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [];

      return Result.success(signalements);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Détail d'un signalement.
  Future<Result<SignalementModel>> getSignalement(String id) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/signalements/$id',
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final signalementData =
          data['signalement'] as Map<String, dynamic>? ?? {};
      return Result.success(SignalementModel.fromJson(signalementData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Met à jour le statut d'un signalement (VET/SUPERVISOR).
  ///
  /// [status] : 'IN_PROGRESS' ou 'RESOLVED'.
  Future<Result<void>> updateSignalementStatus({
    required String id,
    required String status,
  }) async {
    try {
      await _apiClient.patch(
        '/clinic/signalements/$id/status',
        data: {'status': status},
      );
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