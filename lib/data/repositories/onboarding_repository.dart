import 'package:dio/dio.dart';
import 'package:vetcompagnon/config/app_config.dart';
import 'package:vetcompagnon/core/constants/api_endpoints.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/clinic_onboarding_model.dart';

class OnboardingRepository {
  final Dio _dio;
  OnboardingRepository(this._dio);

  String _url(String endpoint) =>
      '${AppConfig.baseUrl}${AppConfig.apiPrefix}$endpoint';

  Map<String, dynamic> _extractData(dynamic response) {
    if (response.data is Map) {
      final raw = response.data['data'];
      if (raw is Map<String, dynamic>) return raw;
      if (raw is Map) return Map<String, dynamic>.from(raw);
      return Map<String, dynamic>.from(response.data as Map);
    }
    return <String, dynamic>{};
  }

  String _errorMsg(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) return data['message'];
    return e.message ?? fallback;
  }

  /// Onboarding VET — crée la clinique.
  Future<Result<Map<String, dynamic>>> onboardClinic(
      ClinicOnboardingRequest request) async {
    try {
      final response =
          await _dio.post(_url(ApiEndpoints.onboardingClinic), data: request.toJson());
      return Result.success(_extractData(response));
    } on DioException catch (e) {
      return Result.failure(
          _errorMsg(e, "Erreur lors de l'inscription de la clinique"),
          e.response?.statusCode);
    } catch (e) {
      return Result.failure('Erreur inattendue: $e');
    }
  }

  /// Onboarding SUPPLIER — crée le profil fournisseur.
  Future<Result<Map<String, dynamic>>> onboardSupplier(
      SupplierOnboardingRequest request) async {
    try {
      final response = await _dio.post(_url(ApiEndpoints.onboardingSupplier),
          data: request.toJson());
      return Result.success(_extractData(response));
    } on DioException catch (e) {
      return Result.failure(
          _errorMsg(e, "Erreur lors de l'inscription du fournisseur"),
          e.response?.statusCode);
    } catch (e) {
      return Result.failure('Erreur inattendue: $e');
    }
  }

  /// Upload d'un document (DIPLOMA ou PROFESSIONAL_LICENSE).
  Future<Result<Map<String, dynamic>>> uploadDocument({
    required String type,
    required String filePath,
  }) async {
    try {
      final formData = FormData.fromMap({
        'type': type,
        'document': await MultipartFile.fromFile(filePath),
      });
      final response =
          await _dio.post(_url(ApiEndpoints.uploadDocument), data: formData);
      return Result.success(_extractData(response));
    } on DioException catch (e) {
      return Result.failure(
          _errorMsg(e, 'Erreur lors du téléversement du document'),
          e.response?.statusCode);
    } catch (e) {
      return Result.failure('Erreur inattendue: $e');
    }
  }
}
