/// Service d'upload de fichiers (multipart/form-data).
///
/// Gère :
/// - Photos d'animaux (max 5MB, jpg/jpeg/png/webp)
/// - Photos de profil (max 2MB, jpeg/png/jpg/gif)
/// - Documents onboarding (pdf/docx max 2MB, images max 512KB)
/// - Pièces jointes médicales
/// - Médias de signalements (max 5 fichiers)
library;

import 'dart:io';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../core/constants/api_endpoints.dart';
import '../core/errors/exceptions.dart';
import '../core/network/api_client.dart';

/// Type d'upload supporté.
enum UploadType {
  animalPhoto,
  profilePhoto,
  onboardingDocument,
  medicalAttachment,
  signalementMedia,
}

/// Résultat d'un upload.
class UploadResult {
  final String fileUrl;
  final String? fileName;
  final int? fileSizeKb;

  const UploadResult({
    required this.fileUrl,
    this.fileName,
    this.fileSizeKb,
  });
}

/// Service d'upload de fichiers.
class UploadService {
  final ApiClient _apiClient;

  UploadService({required ApiClient apiClient}) : _apiClient = apiClient;

  // =========================================================================
  // 🐾 Upload photo d'animal
  // =========================================================================

  /// Upload une photo d'animal.
  ///
  /// Contraintes API :
  /// - Max 5 MB
  /// - Formats : jpg, jpeg, png, webp
  Future<UploadResult> uploadAnimalPhoto({
    required String animalId,
    required File file,
  }) async {
    await _validateFile(
      file: file,
      maxSize: AppConfig.maxAnimalPhotoSize,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
    );

    final formData = FormData.fromMap({
      'photo': await MultipartFile.fromFile(
        file.path,
        filename: file.uri.pathSegments.last,
      ),
      '_method': 'PATCH',
    });

    final response = await _apiClient.upload<Map<String, dynamic>>(
      ApiEndpoints.animalDetail(animalId),
      formData: formData,
    );

    final data = response.data?['data'] as Map<String, dynamic>?;
    final photoUrl = data?['photo_url'] as String? ?? '';

    return UploadResult(
      fileUrl: photoUrl,
      fileName: file.uri.pathSegments.last,
      fileSizeKb: (file.lengthSync() / 1024).round(),
    );
  }

  // =========================================================================
  // 👤 Upload photo de profil
  // =========================================================================

  /// Upload une photo de profil.
  ///
  /// Contraintes API :
  /// - Max 2 MB
  /// - Formats : jpeg, png, jpg, gif
  Future<UploadResult> uploadProfilePhoto({required File file}) async {
    await _validateFile(
      file: file,
      maxSize: AppConfig.maxProfilePhotoSize,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'gif'],
    );

    final formData = FormData.fromMap({
      'photo': await MultipartFile.fromFile(
        file.path,
        filename: file.uri.pathSegments.last,
      ),
      '_method': 'PATCH',
    });

    final response = await _apiClient.upload<Map<String, dynamic>>(
      ApiEndpoints.me,
      formData: formData,
    );

    final data = response.data?['data'] as Map<String, dynamic>?;
    final photoUrl = data?['photo_url'] as String? ?? '';

    return UploadResult(
      fileUrl: photoUrl,
      fileName: file.uri.pathSegments.last,
      fileSizeKb: (file.lengthSync() / 1024).round(),
    );
  }

  // =========================================================================
  // 📄 Upload document onboarding (diplôme / licence)
  // =========================================================================

  /// Upload un document d'onboarding (diplôme ou licence professionnelle).
  ///
  /// Contraintes API :
  /// - Images (jpg, png) : max 512 KB
  /// - Autres (pdf, docx) : max 2 MB
  Future<UploadResult> uploadOnboardingDocument({
    required File file,
    required String type, // 'DIPLOMA' ou 'PROFESSIONAL_LICENSE'
  }) async {
    final extension = _getExtension(file.path).toLowerCase();
    final isImage = ['jpg', 'jpeg', 'png'].contains(extension);
    final maxSize =
    isImage ? AppConfig.maxDocumentImageSize : AppConfig.maxDocumentSize;

    await _validateFile(
      file: file,
      maxSize: maxSize,
      allowedExtensions: AppConfig.allowedDocumentFormats,
    );

    final formData = FormData.fromMap({
      'type': type,
      'document': await MultipartFile.fromFile(
        file.path,
        filename: file.uri.pathSegments.last,
      ),
    });

    final response = await _apiClient.upload<Map<String, dynamic>>(
      ApiEndpoints.onboardingDocuments,
      formData: formData,
    );

    final data = response.data?['data'] as Map<String, dynamic>?;

    return UploadResult(
      fileUrl: data?['file_url'] as String? ?? '',
      fileName: file.uri.pathSegments.last,
      fileSizeKb: (file.lengthSync() / 1024).round(),
    );
  }

  // =========================================================================
  // 🩺 Upload pièce jointe médicale
  // =========================================================================

  /// Upload une pièce jointe sur un rapport médical.
  Future<UploadResult> uploadMedicalAttachment({
    required String reportId,
    required File file,
    String? category,
    String? description,
  }) async {
    await _validateFile(
      file: file,
      maxSize: AppConfig.maxDocumentSize,
      allowedExtensions: AppConfig.allowedDocumentFormats,
    );

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.uri.pathSegments.last,
      ),
      if (category != null) 'category': category,
      if (description != null) 'description': description,
    });

    final response = await _apiClient.upload<Map<String, dynamic>>(
      ApiEndpoints.medicalReportAttachments(reportId),
      formData: formData,
    );

    final data = response.data?['data'] as Map<String, dynamic>?;

    return UploadResult(
      fileUrl: data?['file_path'] as String? ?? '',
      fileName: data?['file_name'] as String? ?? file.uri.pathSegments.last,
      fileSizeKb: (file.lengthSync() / 1024).round(),
    );
  }

  // =========================================================================
  // 🚨 Upload médias signalement
  // =========================================================================

  /// Upload les médias d'un signalement (max 5 fichiers).
  ///
  /// Retourne la liste des URLs uploadées.
  Future<List<String>> uploadSignalementMedia({
    required String signalementId,
    required List<File> files,
  }) async {
    if (files.length > 5) {
      throw const ValidationException(
        message: 'Maximum 5 fichiers autorisés par signalement.',
        errors: {'media': ['Maximum 5 fichiers autorisés.']},
      );
    }

    final List<MultipartFile> multipartFiles = [];
    for (final file in files) {
      await _validateFile(
        file: file,
        maxSize: AppConfig.maxAnimalPhotoSize,
        allowedExtensions: AppConfig.allowedImageFormats,
      );
      multipartFiles.add(
        await MultipartFile.fromFile(
          file.path,
          filename: file.uri.pathSegments.last,
        ),
      );
    }

    // Note : les médias sont généralement uploadés lors de la création
    // du signalement via FormData. Cette méthode est un helper pour
    // les ajouts ultérieurs si l'API le supporte.
    final formData = FormData.fromMap({
      'media': multipartFiles,
    });

    final response = await _apiClient.upload<Map<String, dynamic>>(
      '${ApiEndpoints.signalements}/$signalementId/media',
      formData: formData,
    );

    final data = response.data?['data'] as Map<String, dynamic>?;
    final mediaUrls = (data?['media_urls'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList() ??
        [];

    return mediaUrls;
  }

  // =========================================================================
  // 🛠️ Helpers de validation
  // =========================================================================

  /// Valide un fichier avant upload.
  Future<void> _validateFile({
    required File file,
    required int maxSize,
    required List<String> allowedExtensions,
  }) async {
    if (!await file.exists()) {
      throw const UploadException(message: 'Le fichier est introuvable.');
    }

    final size = await file.length();
    if (size > maxSize) {
      final maxSizeMb = (maxSize / (1024 * 1024)).toStringAsFixed(1);
      throw UploadException(
        message:
        'Le fichier dépasse la taille maximale autorisée ($maxSizeMb MB).',
        code: 'FILE_TOO_LARGE',
      );
    }

    final extension = _getExtension(file.path).toLowerCase();
    if (!allowedExtensions.contains(extension)) {
      throw UploadException(
        message:
        'Format de fichier non autorisé. Formats acceptés : ${allowedExtensions.join(", ")}.',
        code: 'INVALID_FORMAT',
      );
    }
  }

  /// Extrait l'extension d'un fichier.
  String _getExtension(String path) {
    final segments = path.split('.');
    return segments.length > 1 ? segments.last : '';
  }
}