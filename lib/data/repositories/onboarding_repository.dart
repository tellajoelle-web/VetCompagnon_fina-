/// Repository d'onboarding (clinique, fournisseur, documents).
library;

import 'package:dio/dio.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/result.dart';
import '../models/clinic_model.dart';
import '../models/clinic_onboarding_model.dart';

/// Repository d'onboarding.
class OnboardingRepository {
  final ApiClient _apiClient;

  OnboardingRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  // =========================================================================
  // 🏥 Onboarding clinique (VET)
  // =========================================================================

  /// Enregistre les informations de la clinique.
  Future<Result<ClinicModel>> onboardingClinic({
    required String clinicName,
    required String address,
    required String country,
    required String phone,
    double? gpsLat,
    double? gpsLng,
    List<String>? openingHours,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/onboarding/clinic',
        data: {
          'clinic_name': clinicName,
          'address': address,
          'country': country,
          'phone': phone,
          if (gpsLat != null) 'gps_lat': gpsLat,
          if (gpsLng != null) 'gps_lng': gpsLng,
          if (openingHours != null) 'opening_hours': openingHours,
        },
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final clinicData = data['clinic'] as Map<String, dynamic>? ?? data;
      return Result.success(ClinicModel.fromJson(clinicData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 🏭 Onboarding fournisseur (SUPPLIER)
  // =========================================================================

  /// Enregistre les informations du fournisseur.
  Future<Result<SupplierOnboardingResponse>> onboardingSupplier({
    required String companyName,
    required String country,
    String? description,
    String? address,
    String? coverageRegion,
    String? phone,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/onboarding/supplier',
        data: {
          'company_name': companyName,
          'country': country,
          if (description != null) 'description': description,
          if (address != null) 'address': address,
          if (coverageRegion != null) 'coverage_region': coverageRegion,
          if (phone != null) 'phone': phone,
        },
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(SupplierOnboardingResponse.fromJson(data));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 📄 Documents onboarding
  // =========================================================================

  /// Upload un document onboarding (diplôme ou licence).
  ///
  /// [file] : MultipartFile créé depuis un File local.
  /// [type] : 'DIPLOMA' ou 'PROFESSIONAL_LICENSE'.
  Future<Result<OnboardingDocumentModel>> uploadDocument({
    required String type,
    required MultipartFile file,
  }) async {
    try {
      final formData = FormData.fromMap({
        'type': type,
        'document': file,
      });

      final response = await _apiClient.upload<Map<String, dynamic>>(
        '/onboarding/documents',
        formData: formData,
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(OnboardingDocumentModel.fromJson(data));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Liste les documents onboarding.
  Future<Result<List<OnboardingDocumentModel>>> listDocuments() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/onboarding/documents',
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final documents = (data['documents'] as List<dynamic>?)
          ?.map(
            (e) =>
            OnboardingDocumentModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [];

      return Result.success(documents);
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

/// Réponse d'onboarding fournisseur.
class SupplierOnboardingResponse {
  final String? supplierId;
  final bool isSetupCompleted;
  final String? accountStatus;

  const SupplierOnboardingResponse({
    this.supplierId,
    this.isSetupCompleted = false,
    this.accountStatus,
  });

  factory SupplierOnboardingResponse.fromJson(Map<String, dynamic> json) {
    return SupplierOnboardingResponse(
      supplierId: json['supplier_id'] as String?,
      isSetupCompleted: json['is_setup_completed'] as bool? ?? false,
      accountStatus: json['account_status'] as String?,
    );
  }
}