/// Repository de gestion des notifications in-app et campagnes.
library;

import 'package:dio/dio.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/result.dart';
import '../models/api_response_model.dart';
import '../models/notification_model.dart';

/// Repository de gestion des notifications.
class NotificationRepository {
  final ApiClient _apiClient;

  NotificationRepository({required ApiClient apiClient})
      : _apiClient = apiClient;

  // =========================================================================
  // 🔔 Notifications in-app
  // =========================================================================

  /// Récupère l'historique complet des notifications.
  Future<Result<NotificationsListModel>> listNotifications() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.notifications,
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(NotificationsListModel.fromJson(data));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Marque une notification spécifique comme lue.
  Future<Result<void>> markAsRead(String id) async {
    try {
      await _apiClient.patch(ApiEndpoints.notificationRead(id));
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Marque toutes les notifications comme lues.
  Future<Result<void>> markAllAsRead() async {
    try {
      await _apiClient.patch(ApiEndpoints.notificationsReadAll);
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 📣 Campagnes & Annonces
  // =========================================================================

  /// Envoie une campagne ou une annonce.
  Future<Result<CampaignModel>> createCampaign(CampaignFormData data) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.notificationsCampaigns,
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final campaignData =
          responseData['campaign'] as Map<String, dynamic>? ?? {};
      return Result.success(CampaignModel.fromJson(campaignData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Liste les campagnes (comportement variable selon le rôle).
  ///
  /// - CLIENT : campagnes actives seulement, 20 par page
  /// - VET/SUPERVISOR : toutes les campagnes, 50 par page
  /// - SUPPLIER : historique d'annonces, 50 par page
  Future<Result<PaginatedResponse<CampaignModel>>> listCampaigns({
    String? startDate,
    String? endDate,
    int? page,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.notificationsCampaigns,
        queryParameters: {
          if (startDate != null) 'start_date': startDate,
          if (endDate != null) 'end_date': endDate,
          if (page != null) 'page': page,
        },
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final campaigns = (data['campaigns'] as List<dynamic>?)
          ?.map(
            (e) => CampaignModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [];

      final meta = data['meta'] as Map<String, dynamic>? ?? {};
      final pagination = PaginationMeta.fromJson(meta);

      return Result.success(
        PaginatedResponse(
          status: response.data?['status'] as int? ?? 200,
          message: response.data?['message'] as String? ?? '',
          data: campaigns,
          pagination: pagination,
        ),
      );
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