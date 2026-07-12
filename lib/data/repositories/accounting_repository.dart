/// Repository de gestion de la comptabilité (factures, devis, dépenses).
library;

import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/result.dart';
import '../models/accounting_model.dart';
import '../models/api_response_model.dart';

/// Repository de gestion de la comptabilité.
class AccountingRepository {
  final ApiClient _apiClient;

  AccountingRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  // =========================================================================
  // 📊 Dashboard
  // =========================================================================

  /// Récupère le dashboard comptable (KPI + 5 derniers documents).
  Future<Result<AccountingDashboardModel>> getDashboard({
    String? from,
    String? to,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.accountingDashboard,
        queryParameters: {
          if (from != null) 'from': from,
          if (to != null) 'to': to,
        },
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(AccountingDashboardModel.fromJson(data));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 📄 Documents (Factures & Devis)
  // =========================================================================

  /// Liste les documents comptables (paginé — 20 par page).
  Future<Result<PaginatedResponse<AccountingDocumentSummaryModel>>>
  listDocuments({
    String? type,
    String? status,
    String? clientId,
    int? page,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.accountingDocuments,
        queryParameters: {
          if (type != null) 'type': type,
          if (status != null) 'status': status,
          if (clientId != null) 'client_id': clientId,
          if (page != null) 'page': page,
        },
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final documents = (data['data'] as List<dynamic>?)
          ?.map(
            (e) => AccountingDocumentSummaryModel.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList() ??
          [];

      final pagination = PaginationMeta(
        total: data['total'] as int? ?? 0,
        perPage: data['per_page'] as int? ?? 20,
        currentPage: data['current_page'] as int? ?? 1,
        lastPage: data['last_page'] as int? ?? 1,
        nextPageUrl: data['next_page_url'] as String?,
        prevPageUrl: data['prev_page_url'] as String?,
      );

      return Result.success(
        PaginatedResponse(
          status: response.data?['status'] as int? ?? 200,
          message: response.data?['message'] as String? ?? '',
          data: documents,
          pagination: pagination,
        ),
      );
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Crée un brouillon (devis ou facture).
  Future<Result<AccountingDocumentModel>> createDocument(
      AccountingDocumentFormData data,
      ) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.accountingDocuments,
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final documentData =
          responseData['document'] as Map<String, dynamic>? ?? {};
      return Result.success(AccountingDocumentModel.fromJson(documentData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Détail d'un document comptable.
  Future<Result<AccountingDocumentModel>> getDocument(String id) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.accountingDocumentDetail(id),
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final documentData =
          data['document'] as Map<String, dynamic>? ?? {};
      return Result.success(AccountingDocumentModel.fromJson(documentData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Modifie un brouillon (uniquement si statut = DRAFT).
  Future<Result<void>> updateDocument({
    required String id,
    required AccountingDocumentFormData data,
  }) async {
    try {
      await _apiClient.patch(
        ApiEndpoints.accountingDocumentDetail(id),
        data: data.toJson(),
      );
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Valide un document (DRAFT → VALIDATED).
  ///
  /// Décrémente automatiquement le stock si applicable.
  Future<Result<void>> validateDocument(String id) async {
    try {
      await _apiClient.patch(
        ApiEndpoints.accountingDocumentValidate(id),
      );
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Enregistre un paiement sur une facture VALIDATED.
  Future<Result<PaymentResponse>> recordPayment({
    required String id,
    required PaymentFormData data,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.accountingDocumentPayment(id),
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(PaymentResponse.fromJson(responseData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Convertit un devis en facture.
  Future<Result<ConversionResponse>> convertToInvoice(String id) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.accountingDocumentConvert(id),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(ConversionResponse.fromJson(responseData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Annule un document (irréversible).
  Future<Result<void>> cancelDocument({
    required String id,
    required String cancelReason,
  }) async {
    try {
      await _apiClient.patch(
        ApiEndpoints.accountingDocumentCancel(id),
        data: {'cancel_reason': cancelReason},
      );
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Exporte les données comptables en CSV.
  ///
  /// Retourne les bytes du fichier CSV.
  /// Exporte les données comptables en CSV.
  ///
  /// Retourne les bytes du fichier CSV.
  Future<Result<Uint8List>> exportCsv({
    String? from,
    String? to,
  }) async {
    try {
      final response = await _apiClient.get<ResponseBody>(
        ApiEndpoints.accountingExport,
        queryParameters: {
          if (from != null) 'from': from,
          if (to != null) 'to': to,
        },
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.data == null) {
        return const Result.error(
          ServerFailure(message: 'Export vide.'),
        );
      }

      // Collecte tous les chunks du stream
      final chunks = <int>[];
      await for (final chunk in response.data!.stream) {
        chunks.addAll(chunk);
      }

      return Result.success(Uint8List.fromList(chunks));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }
  // =========================================================================
  // 💸 Dépenses de clinique
  // =========================================================================

  /// Liste les dépenses de la clinique (paginé — 20 par page).
  Future<Result<PaginatedResponse<ClinicExpenseModel>>> listExpenses({
    String? status,
    String? category,
    String? from,
    String? to,
    int? page,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.accountingExpenses,
        queryParameters: {
          if (status != null) 'status': status,
          if (category != null) 'category': category,
          if (from != null) 'from': from,
          if (to != null) 'to': to,
          if (page != null) 'page': page,
        },
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final expenses = (data['data'] as List<dynamic>?)
          ?.map(
            (e) => ClinicExpenseModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [];

      final pagination = PaginationMeta(
        total: data['total'] as int? ?? 0,
        perPage: data['per_page'] as int? ?? 20,
        currentPage: data['current_page'] as int? ?? 1,
        lastPage: data['last_page'] as int? ?? 1,
        nextPageUrl: data['next_page_url'] as String?,
        prevPageUrl: data['prev_page_url'] as String?,
      );

      return Result.success(
        PaginatedResponse(
          status: response.data?['status'] as int? ?? 200,
          message: response.data?['message'] as String? ?? '',
          data: expenses,
          pagination: pagination,
        ),
      );
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Enregistre une dépense.
  Future<Result<ClinicExpenseModel>> createExpense(
      ClinicExpenseFormData data,
      ) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.accountingExpenses,
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final expenseData =
          responseData['expense'] as Map<String, dynamic>? ?? {};
      return Result.success(ClinicExpenseModel.fromJson(expenseData));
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

/// Réponse d'enregistrement de paiement.
class PaymentResponse {
  final String paymentId;
  final String newDocumentStatus;
  final double amountPaidTotal;
  final double amountDue;

  const PaymentResponse({
    required this.paymentId,
    required this.newDocumentStatus,
    required this.amountPaidTotal,
    required this.amountDue,
  });

  factory PaymentResponse.fromJson(Map<String, dynamic> json) {
    return PaymentResponse(
      paymentId: json['payment_id'] as String? ?? '',
      newDocumentStatus: json['new_document_status'] as String? ?? '',
      amountPaidTotal: (json['amount_paid_total'] as num?)?.toDouble() ?? 0.0,
      amountDue: (json['amount_due'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Réponse de conversion devis → facture.
class ConversionResponse {
  final String newInvoiceId;
  final String documentType;
  final String number;

  const ConversionResponse({
    required this.newInvoiceId,
    required this.documentType,
    required this.number,
  });

  factory ConversionResponse.fromJson(Map<String, dynamic> json) {
    return ConversionResponse(
      newInvoiceId: json['new_invoice_id'] as String? ?? '',
      documentType: json['document_type'] as String? ?? 'INVOICE',
      number: json['number'] as String? ?? '',
    );
  }
}