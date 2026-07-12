/// Provider de gestion de la comptabilité.
///
/// Gère :
/// - Dashboard comptable (KPI + 5 derniers documents)
/// - Liste paginée des documents (factures/devis)
/// - CRUD documents (create/detail/update)
/// - Workflows : validate, payment, convert, cancel
/// - Dépenses de clinique
/// - Export CSV
library;

import 'package:flutter/foundation.dart';

import '../core/errors/failures.dart';
import '../core/utils/result.dart';
import '../data/models/accounting_model.dart';
import '../data/models/api_response_model.dart';
import '../data/repositories/accounting_repository.dart';

enum ViewState { initial, loading, success, error }

/// Provider de gestion de la comptabilité.
class AccountingProvider extends ChangeNotifier {
  final AccountingRepository _repository;

  AccountingProvider({required AccountingRepository repository})
      : _repository = repository;

  // =========================================================================
  // État — Dashboard
  // =========================================================================

  ViewState _dashboardState = ViewState.initial;
  ViewState get dashboardState => _dashboardState;

  AccountingDashboardModel? _dashboard;
  AccountingDashboardModel? get dashboard => _dashboard;

  Failure? _dashboardFailure;
  Failure? get dashboardFailure => _dashboardFailure;

  // =========================================================================
  // État — Documents (liste paginée)
  // =========================================================================

  ViewState _documentsState = ViewState.initial;
  ViewState get documentsState => _documentsState;

  List<AccountingDocumentSummaryModel> _documents = [];
  List<AccountingDocumentSummaryModel> get documents => _documents;

  PaginationMeta? _documentsPagination;
  PaginationMeta? get documentsPagination => _documentsPagination;

  int _documentsCurrentPage = 1;
  int get documentsCurrentPage => _documentsCurrentPage;

  Failure? _documentsFailure;
  Failure? get documentsFailure => _documentsFailure;

  // =========================================================================
  // État — Détail document
  // =========================================================================

  ViewState _documentDetailState = ViewState.initial;
  ViewState get documentDetailState => _documentDetailState;

  AccountingDocumentModel? _currentDocument;
  AccountingDocumentModel? get currentDocument => _currentDocument;

  Failure? _documentDetailFailure;
  Failure? get documentDetailFailure => _documentDetailFailure;

  // =========================================================================
  // État — Dépenses
  // =========================================================================

  ViewState _expensesState = ViewState.initial;
  ViewState get expensesState => _expensesState;

  List<ClinicExpenseModel> _expenses = [];
  List<ClinicExpenseModel> get expenses => _expenses;

  PaginationMeta? _expensesPagination;
  PaginationMeta? get expensesPagination => _expensesPagination;

  Failure? _expensesFailure;
  Failure? get expensesFailure => _expensesFailure;

  // =========================================================================
  // État — Actions
  // =========================================================================

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  Failure? _actionFailure;
  Failure? get actionFailure => _actionFailure;

  // =========================================================================
  // Dashboard
  // =========================================================================

  Future<void> loadDashboard({String? from, String? to}) async {
    _dashboardState = ViewState.loading;
    _dashboardFailure = null;
    notifyListeners();

    final result = await _repository.getDashboard(from: from, to: to);

    await result.fold(
      onSuccess: (dashboard) {
        _dashboard = dashboard;
        _dashboardState = ViewState.success;
      },
      onError: (failure) {
        _dashboardFailure = failure;
        _dashboardState = ViewState.error;
      },
    );

    notifyListeners();
  }

  // =========================================================================
  // Documents — Liste paginée
  // =========================================================================

  Future<void> loadDocuments({
    String? type,
    String? status,
    String? clientId,
    int page = 1,
    bool refresh = false,
  }) async {
    if (_documentsState == ViewState.loading && !refresh) return;

    _documentsState = ViewState.loading;
    _documentsFailure = null;
    _documentsCurrentPage = page;
    notifyListeners();

    final result = await _repository.listDocuments(
      type: type,
      status: status,
      clientId: clientId,
      page: page,
    );

    await result.fold(
      onSuccess: (response) {
        if (page == 1) {
          _documents = response.data;
        } else {
          _documents = [..._documents, ...response.data];
        }
        _documentsPagination = response.pagination;
        _documentsState = ViewState.success;
      },
      onError: (failure) {
        _documentsFailure = failure;
        _documentsState = ViewState.error;
      },
    );

    notifyListeners();
  }

  Future<void> loadMoreDocuments({
    String? type,
    String? status,
    String? clientId,
  }) async {
    if (_documentsPagination == null || !_documentsPagination!.hasMore) return;
    if (_documentsState == ViewState.loading) return;

    await loadDocuments(
      type: type,
      status: status,
      clientId: clientId,
      page: _documentsCurrentPage + 1,
    );
  }

  // =========================================================================
  // Document — Détail
  // =========================================================================

  Future<void> loadDocumentDetail(String id) async {
    _documentDetailState = ViewState.loading;
    _documentDetailFailure = null;
    notifyListeners();

    final result = await _repository.getDocument(id);

    await result.fold(
      onSuccess: (document) {
        _currentDocument = document;
        _documentDetailState = ViewState.success;
      },
      onError: (failure) {
        _documentDetailFailure = failure;
        _documentDetailState = ViewState.error;
      },
    );

    notifyListeners();
  }

  // =========================================================================
  // Document — Créer (brouillon)
  // =========================================================================

  Future<AccountingDocumentModel?> createDocument(
      AccountingDocumentFormData data,
      ) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    AccountingDocumentModel? created;
    final result = await _repository.createDocument(data);

    await result.fold(
      onSuccess: (document) {
        created = document;
        _documents = [
          AccountingDocumentSummaryModel(
            id: document.id,
            number: document.number,
            documentType: document.documentType,
            source: document.source,
            client: document.client,
            animal: document.animal,
            totalAmount: document.totalAmount,
            amountPaid: document.amountPaid,
            documentStatus: document.documentStatus,
            issuedAt: document.issuedAt,
          ),
          ..._documents,
        ];
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return created;
  }

  // =========================================================================
  // Document — Modifier (brouillon uniquement)
  // =========================================================================

  Future<bool> updateDocument({
    required String id,
    required AccountingDocumentFormData data,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _repository.updateDocument(id: id, data: data);

    bool success = false;
    await result.fold(
      onSuccess: (_) {
        // Recharge le détail pour avoir les données à jour
        loadDocumentDetail(id);
        success = true;
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return success;
  }

  // =========================================================================
  // Document — Valider (DRAFT → VALIDATED)
  // =========================================================================

  Future<bool> validateDocument(String id) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _repository.validateDocument(id);

    bool success = false;
    await result.fold(
      onSuccess: (_) {
        // Met à jour dans la liste
        final index = _documents.indexWhere((d) => d.id == id);
        if (index != -1) {
          _documents[index] = AccountingDocumentSummaryModel(
            id: _documents[index].id,
            number: _documents[index].number,
            documentType: _documents[index].documentType,
            source: _documents[index].source,
            client: _documents[index].client,
            animal: _documents[index].animal,
            totalAmount: _documents[index].totalAmount,
            amountPaid: _documents[index].amountPaid,
            documentStatus: 'VALIDATED',
            issuedAt: _documents[index].issuedAt,
          );
        }
        // Recharge le détail
        if (_currentDocument?.id == id) {
          loadDocumentDetail(id);
        }
        success = true;
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return success;
  }

  // =========================================================================
  // Document — Paiement
  // =========================================================================

  Future<PaymentResponse?> recordPayment({
    required String id,
    required PaymentFormData data,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    PaymentResponse? response;
    final result = await _repository.recordPayment(id: id, data: data);

    await result.fold(
      onSuccess: (res) {
        response = res;
        // Met à jour le statut dans la liste
        final index = _documents.indexWhere((d) => d.id == id);
        if (index != -1) {
          _documents[index] = AccountingDocumentSummaryModel(
            id: _documents[index].id,
            number: _documents[index].number,
            documentType: _documents[index].documentType,
            source: _documents[index].source,
            client: _documents[index].client,
            animal: _documents[index].animal,
            totalAmount: _documents[index].totalAmount,
            amountPaid: res.amountPaidTotal,
            documentStatus: res.newDocumentStatus,
            issuedAt: _documents[index].issuedAt,
          );
        }
        // Recharge le détail
        if (_currentDocument?.id == id) {
          loadDocumentDetail(id);
        }
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return response;
  }

  // =========================================================================
  // Document — Convertir devis → facture
  // =========================================================================

  Future<ConversionResponse?> convertToInvoice(String id) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    ConversionResponse? response;
    final result = await _repository.convertToInvoice(id);

    await result.fold(
      onSuccess: (res) {
        response = res;
        // Recharge la liste pour avoir la nouvelle facture
        loadDocuments(page: 1, refresh: true);
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return response;
  }

  // =========================================================================
  // Document — Annuler
  // =========================================================================

  Future<bool> cancelDocument({
    required String id,
    required String cancelReason,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _repository.cancelDocument(
      id: id,
      cancelReason: cancelReason,
    );

    bool success = false;
    await result.fold(
      onSuccess: (_) {
        // Retire de la liste ou met à jour
        final index = _documents.indexWhere((d) => d.id == id);
        if (index != -1) {
          _documents[index] = AccountingDocumentSummaryModel(
            id: _documents[index].id,
            number: _documents[index].number,
            documentType: _documents[index].documentType,
            source: _documents[index].source,
            client: _documents[index].client,
            animal: _documents[index].animal,
            totalAmount: _documents[index].totalAmount,
            amountPaid: _documents[index].amountPaid,
            documentStatus: 'CANCELLED',
            issuedAt: _documents[index].issuedAt,
          );
        }
        if (_currentDocument?.id == id) {
          loadDocumentDetail(id);
        }
        success = true;
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return success;
  }

  // =========================================================================
  // Dépenses — Liste paginée
  // =========================================================================

  Future<void> loadExpenses({
    String? status,
    String? category,
    String? from,
    String? to,
    int page = 1,
    bool refresh = false,
  }) async {
    if (_expensesState == ViewState.loading && !refresh) return;

    _expensesState = ViewState.loading;
    _expensesFailure = null;
    notifyListeners();

    final result = await _repository.listExpenses(
      status: status,
      category: category,
      from: from,
      to: to,
      page: page,
    );

    await result.fold(
      onSuccess: (response) {
        if (page == 1) {
          _expenses = response.data;
        } else {
          _expenses = [..._expenses, ...response.data];
        }
        _expensesPagination = response.pagination;
        _expensesState = ViewState.success;
      },
      onError: (failure) {
        _expensesFailure = failure;
        _expensesState = ViewState.error;
      },
    );

    notifyListeners();
  }

  Future<void> loadMoreExpenses({
    String? status,
    String? category,
    String? from,
    String? to,
  }) async {
    if (_expensesPagination == null || !_expensesPagination!.hasMore) return;
    if (_expensesState == ViewState.loading) return;

    await loadExpenses(
      status: status,
      category: category,
      from: from,
      to: to,
      page: (_expensesPagination?.currentPage ?? 1) + 1,
    );
  }

  // =========================================================================
  // Dépenses — Créer
  // =========================================================================

  Future<ClinicExpenseModel?> createExpense(
      ClinicExpenseFormData data,
      ) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    ClinicExpenseModel? created;
    final result = await _repository.createExpense(data);

    await result.fold(
      onSuccess: (expense) {
        created = expense;
        _expenses = [expense, ..._expenses];
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return created;
  }

  // =========================================================================
  // Export CSV
  // =========================================================================

  Future<List<int>?> exportCsv({String? from, String? to}) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    List<int>? bytes;
    final result = await _repository.exportCsv(from: from, to: to);

    await result.fold(
      onSuccess: (data) {
        bytes = data;
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return bytes;
  }

  // =========================================================================
  // Helpers
  // =========================================================================

  void clearCurrentDocument() {
    _currentDocument = null;
    _documentDetailState = ViewState.initial;
    _documentDetailFailure = null;
    notifyListeners();
  }

  void clearDocuments() {
    _documents = [];
    _documentsPagination = null;
    _documentsState = ViewState.initial;
    _documentsFailure = null;
    notifyListeners();
  }

  void clearExpenses() {
    _expenses = [];
    _expensesPagination = null;
    _expensesState = ViewState.initial;
    _expensesFailure = null;
    notifyListeners();
  }

  void clearActionFailure() {
    _actionFailure = null;
    notifyListeners();
  }
}