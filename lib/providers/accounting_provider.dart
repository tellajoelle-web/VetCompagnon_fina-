import 'package:flutter/foundation.dart';

import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/accounting_model.dart';
import 'package:vetcompagnon/data/repositories/accounting_repository.dart';

class AccountingProvider extends ChangeNotifier {
  final AccountingRepository _repo;
  AccountingProvider(this._repo);

  Map<String, dynamic>? _dashboard;
  List<AccountingDocument> _documents = [];
  List<ClinicExpense> _expenses = [];
  bool _isLoading = false;
  String? _error;

  Map<String, dynamic>? get dashboard => _dashboard;
  List<AccountingDocument> get documents => _documents;
  List<ClinicExpense> get expenses => _expenses;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadDashboard() async {
    final result = await _repo.getDashboard();
    if (result is Success) { _dashboard = result.data; notifyListeners(); }
  }

  Future<void> loadDocuments({String? type, String? status}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    final result = await _repo.getDocuments(type: type, status: status);
    switch (result) {
      case Success(:final data): _documents = data;
      case Failure(:final message): _error = message;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadExpenses() async {
    final result = await _repo.getExpenses();
    switch (result) {
      case Success(:final data): _expenses = data;
      case Failure(): break;
    }
    notifyListeners();
  }

  Future<bool> createDocument(Map<String, dynamic> body) async {
    final result = await _repo.createDocument(body);
    if (result is Success) { await loadDocuments(); return true; }
    if (result is Failure) _error = (result as Failure).message;
    return false;
  }

  Future<bool> validateDocument(String id) async {
    final result = await _repo.validateDocument(id);
    if (result is Success) { await loadDocuments(); return true; }
    return false;
  }

  Future<bool> cancelDocument(String id, String reason) async {
    final result = await _repo.cancelDocument(id, reason);
    if (result is Success) { await loadDocuments(); return true; }
    return false;
  }

  Future<bool> recordPayment(String id, double amount, String method, {String? reference}) async {
    final result = await _repo.recordPayment(id, amount: amount, paymentMethod: method, reference: reference);
    if (result is Success) { await loadDocuments(); return true; }
    if (result is Failure) _error = (result as Failure).message;
    return false;
  }

  Future<bool> convertToInvoice(String id) async {
    final result = await _repo.convertToInvoice(id);
    if (result is Success) { await loadDocuments(); return true; }
    return false;
  }

  Future<bool> createExpense(Map<String, dynamic> body) async {
    final result = await _repo.createExpense(body);
    if (result is Success) { await loadExpenses(); return true; }
    if (result is Failure) _error = (result as Failure).message;
    return false;
  }
}
