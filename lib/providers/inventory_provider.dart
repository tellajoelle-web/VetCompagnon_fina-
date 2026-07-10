import 'package:flutter/foundation.dart';

import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/inventory_model.dart';
import 'package:vetcompagnon/data/repositories/inventory_repository.dart';

class InventoryProvider extends ChangeNotifier {
  final InventoryRepository _repo;
  InventoryProvider(this._repo);

  List<InventoryItem> _items = [];
  List<InventoryCategory> _categories = [];
  List<SaleModel> _sales = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';

  List<InventoryItem> get items => _items;
  List<InventoryCategory> get categories => _categories;
  List<SaleModel> get sales => _sales;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadItems() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    final result = await _repo.getItems(status: 'ACTIVE', search: _searchQuery.isEmpty ? null : _searchQuery);
    switch (result) {
      case Success(:final data): _items = data;
      case Failure(:final message): _error = message;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadCategories() async {
    final result = await _repo.getCategories();
    switch (result) {
      case Success(:final data): _categories = data;
      case Failure(): break;
    }
    notifyListeners();
  }

  Future<void> loadSales() async {
    final result = await _repo.getSales();
    switch (result) {
      case Success(:final data): _sales = data;
      case Failure(): break;
    }
    notifyListeners();
  }

  void setSearchQuery(String q) { _searchQuery = q; }

  Future<bool> createItem(Map<String, dynamic> body) async {
    final result = await _repo.createItem(body);
    if (result is Success) { await loadItems(); return true; }
    if (result is Failure) _error = (result as Failure).message;
    return false;
  }

  Future<bool> updateItem(String id, Map<String, dynamic> body) async {
    final result = await _repo.updateItem(id, body);
    if (result is Success) { await loadItems(); return true; }
    if (result is Failure) _error = (result as Failure).message;
    return false;
  }

  Future<bool> archiveItem(String id) async {
    final result = await _repo.archiveItem(id);
    if (result is Success) { await loadItems(); return true; }
    return false;
  }

  Future<bool> adjustStock(String id, {required String movementType, required double quantity, required String reason, String? notes}) async {
    final result = await _repo.adjustStock(id, movementType: movementType, quantity: quantity, reason: reason, notes: notes);
    if (result is Success) { await loadItems(); return true; }
    return false;
  }

  Future<List<StockMovement>> getMovements(String id) async {
    final result = await _repo.getMovements(id);
    switch (result) {
      case Success(:final data): return data;
      default: return [];
    }
  }

  Future<bool> recordSale({required String itemId, required double quantitySold, required double amountPaid, String? clientId, String? animalId}) async {
    final result = await _repo.recordSale(itemId: itemId, quantitySold: quantitySold, amountPaid: amountPaid, clientId: clientId, animalId: animalId);
    if (result is Success) { await loadItems(); return true; }
    if (result is Failure) _error = (result as Failure).message;
    return false;
  }
}
