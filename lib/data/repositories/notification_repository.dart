import 'package:dio/dio.dart';
import 'package:vetcompagnon/config/app_config.dart';
import 'package:vetcompagnon/core/constants/api_endpoints.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/notification_model.dart';

class NotificationRepository {
  final Dio _dio;
  NotificationRepository(this._dio);

  String _url(String endpoint) =>
      '${AppConfig.baseUrl}${AppConfig.apiPrefix}$endpoint';

  Future<Result<({List<AppNotification> notifications, int unreadCount})>>
      getNotifications() async {
    try {
      final response = await _dio.get(_url(ApiEndpoints.notifications));
      final data = response.data['data'] as Map<String, dynamic>?;
      final unreadCount = data?['unread_count'] ?? 0;
      final list = (data?['notifications'] as List? ?? [])
          .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
          .toList();
      return Result.success(
          (notifications: list, unreadCount: unreadCount as int));
    } on DioException catch (e) {
      final msg = (e.response?.data is Map
              ? e.response?.data['message']
              : null) ??
          e.message ??
          'Erreur lors du chargement des notifications';
      return Result.failure(
        msg is String ? msg : msg.toString(),
        e.response?.statusCode,
      );
    } catch (e) {
      return Result.failure(
          'Erreur inattendue: $e');
    }
  }

  Future<Result<void>> markAsRead(String id) async {
    try {
      final path = ApiEndpoints.readNotification.replaceAll('{id}', id);
      await _dio.patch(_url(path));
      return Result.success(null);
    } on DioException catch (e) {
      final msg = (e.response?.data is Map
              ? e.response?.data['message']
              : null) ??
          e.message ??
          'Erreur lors du marquage de la notification';
      return Result.failure(
        msg is String ? msg : msg.toString(),
        e.response?.statusCode,
      );
    } catch (e) {
      return Result.failure('Erreur inattendue: $e');
    }
  }

  Future<Result<void>> markAllAsRead() async {
    try {
      await _dio.patch(_url(ApiEndpoints.readAllNotifications));
      return Result.success(null);
    } on DioException catch (e) {
      final msg = (e.response?.data is Map
              ? e.response?.data['message']
              : null) ??
          e.message ??
          'Erreur lors du marquage des notifications';
      return Result.failure(
        msg is String ? msg : msg.toString(),
        e.response?.statusCode,
      );
    } catch (e) {
      return Result.failure('Erreur inattendue: $e');
    }
  }
}
