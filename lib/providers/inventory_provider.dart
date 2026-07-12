/// Provider de gestion de l'inventaire.
///
/// Gère :
/// - Catalogue des produits (liste + détail)
/// - CRUD produits
/// - Mouvements de stock (ajustements IN/OUT)
/// - Ventes au comptoir
/// - Alertes (stock bas + péremption)
/// - Import depuis le catalogue de référence
library;

import 'package:flutter/foundation.dart';

import '../core/errors/failures.dart';
import '../core/utils/result.dart';
import '../data/models/inventory_model.dart';
import '../data/repositories/inventory_repository.dart';

enum ViewState { initial, loading, success, error }

/// Provider de gestion de l'inventaire.
class InventoryProvider extends ChangeNotifier {
  final InventoryRepository _repository;

  InventoryProvider({required InventoryRepository repository})
      : _repository = repository;

  // =========================================================================
  // État — Catalogue
  // =========================================================================

  ViewState _listState = ViewState.initial;
  ViewState get listState => _listState;

  List<InventoryItemModel> _items = [];
  List<InventoryItemModel> get items => _items;

  Failure? _listFailure;
  Failure? get listFailure => _listFailure;

  // =========================================================================
  // État — Détail
  // =========================================================================

  ViewState _detailState = ViewState.initial;
  ViewState get detailState => _detailState;

  InventoryItemModel? _currentItem;
  InventoryItemModel? get currentItem => _currentItem;

  Failure? _detailFailure;
  Failure? get detailFailure => _detailFailure;

  // =========================================================================
  // État — Catégories
  // =========================================================================

  List<InventoryCategoryModel> _categories = [];
  List<InventoryCategoryModel> get categories => _categories;

  // =========================================================================
  // État — Alertes
  // =========================================================================

  StockAlertsModel? _alerts;
  StockAlertsModel? get alerts => _alerts;

  // =========================================================================
  // État — Mouvements
  // =========================================================================

  List<StockMovementModel> _movements = [];
  List<StockMovementModel> get movements => _movements;

  // =========================================================================
  // État — Ventes
  // =========================================================================

  List<ClinicSaleModel> _sales = [];
  List<ClinicSaleModel> get sales => _sales;

  // =========================================================================
  // État — Actions
  // =========================================================================

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  Failure? _actionFailure;
  Failure? get actionFailure => _actionFailure;

  // =========================================================================
  // Catalogue — Liste
  // =========================================================================

  Future<void> loadItems({
    String? status,
    String? category,
    bool? lowStock,
    String? search,
  }) async {
    _listState = ViewState.loading;
    _listFailure = null;
    notifyListeners();

    final result = await _repository.listItems(
      status: status,
      category: category,
      lowStock: lowStock,
      search: search,
    );

    await result.fold(
      onSuccess: (list) {
        _items = list;
        _listState = ViewState.success;
      },
      onError: (failure) {
        _listFailure = failure;
        _listState = ViewState.error;
      },
    );

    notifyListeners();
  }

  // =========================================================================
  // Catalogue — Détail
  // =========================================================================

  Future<void> loadItemDetail(String id) async {
    _detailState = ViewState.loading;
    _detailFailure = null;
    notifyListeners();

    final result = await _repository.getItem(id);

    await result.fold(
      onSuccess: (item) {
        _currentItem = item;
        _detailState = ViewState.success;
      },
      onError: (failure) {
        _detailFailure = failure;
        _detailState = ViewState.error;
      },
    );

    notifyListeners();
  }

  // =========================================================================
  // Catalogue — CRUD
  // =========================================================================

  Future<InventoryItemModel?> createItem(InventoryItemFormData data) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    InventoryItemModel? created;
    final result = await _repository.createItem(data);

    await result.fold(
      onSuccess: (item) {
        created = item;
        _items = [item, ..._items];
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return created;
  }

  Future<bool> updateItem({
    required String id,
    required InventoryItemFormData data,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _repository.updateItem(id: id, data: data);

    bool success = false;
    await result.fold(
      onSuccess: (item) {
        final index = _items.indexWhere((i) => i.id == id);
        if (index != -1) {
          _items[index] = item;
        }
        if (_currentItem?.id == id) {
          _currentItem = item;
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

  Future<bool> archiveItem(String id) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _repository.archiveItem(id);

    bool success = false;
    await result.fold(
      onSuccess: (_) {
        _items.removeWhere((i) => i.id == id);
        if (_currentItem?.id == id) {
          _currentItem = null;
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
  // Catégories
  // =========================================================================

  Future<void> loadCategories() async {
    if (_categories.isNotEmpty) return;

    final result = await _repository.listCategories();
    await result.fold(
      onSuccess: (list) {
        _categories = list;
      },
      onError: (_) {},
    );
    notifyListeners();
  }

  // =========================================================================
  // Catalogue de référence
  // =========================================================================

  Future<List<ReferenceProductModel>?> searchReferenceProducts({
    String? search,
    String? categoryId,
    bool? all,
    int page = 1,
  }) async {
    _isSubmitting = true;
    notifyListeners();

    List<ReferenceProductModel>? products;
    final result = await _repository.searchReferenceProducts(
      search: search,
      categoryId: categoryId,
      all: all,
      page: page,
    );

    await result.fold(
      onSuccess: (response) {
        products = response.data;
      },
      onError: (_) {},
    );

    _isSubmitting = false;
    notifyListeners();
    return products;
  }

  Future<InventoryItemModel?> importReferenceProduct({
    required String referenceId,
    double? purchasePrice,
    double? salePrice,
    double? alertThreshold,
    String? supplierId,
    String? barcode,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    InventoryItemModel? imported;
    final result = await _repository.importReferenceProduct(
      referenceId: referenceId,
      purchasePrice: purchasePrice,
      salePrice: salePrice,
      alertThreshold: alertThreshold,
      supplierId: supplierId,
      barcode: barcode,
    );

    await result.fold(
      onSuccess: (item) {
        imported = item;
        _items = [item, ..._items];
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return imported;
  }

  Future<List<InventoryItemModel>?> importReferenceProductsBulk({
    required List<String> referenceProductIds,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    List<InventoryItemModel>? imported;
    final result = await _repository.importReferenceProductsBulk(
      referenceProductIds: referenceProductIds,
    );

    await result.fold(
      onSuccess: (list) {
        imported = list;
        _items = [...list, ..._items];
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return imported;
  }

  // =========================================================================
  // Mouvements de stock
  // =========================================================================

  Future<StockMovementModel?> recordAdjustment({
    required String itemId,
    required StockAdjustmentFormData data,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    StockMovementModel? movement;
    final result = await _repository.recordAdjustment(
      itemId: itemId,
      data: data,
    );

    await result.fold(
      onSuccess: (mov) {
        movement = mov;
        // Recharge le détail pour avoir la nouvelle quantité
        loadItemDetail(itemId);
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return movement;
  }

  Future<void> loadMovements({
    required String itemId,
    String? movementType,
    String? from,
    String? to,
  }) async {
    final result = await _repository.listMovements(
      itemId: itemId,
      movementType: movementType,
      from: from,
      to: to,
    );

    await result.fold(
      onSuccess: (list) {
        _movements = list;
      },
      onError: (_) {
        _movements = [];
      },
    );

    notifyListeners();
  }

  // =========================================================================
  // Ventes
  // =========================================================================

  Future<ClinicSaleModel?> createSale(ClinicSaleFormData data) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    ClinicSaleModel? sale;
    final result = await _repository.createSale(data);

    await result.fold(
      onSuccess: (s) {
        sale = s;
        _sales = [s, ..._sales];
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return sale;
  }

  Future<void> loadSales({
    String? sellerId,
    String? itemId,
    String? from,
    String? to,
  }) async {
    final result = await _repository.listSales(
      sellerId: sellerId,
      itemId: itemId,
      from: from,
      to: to,
    );

    await result.fold(
      onSuccess: (list) {
        _sales = list;
      },
      onError: (_) {
        _sales = [];
      },
    );

    notifyListeners();
  }

  Future<bool> flagSaleAnomaly({
    required String saleId,
    required String anomalyNotes,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _repository.flagSaleAnomaly(
      saleId: saleId,
      anomalyNotes: anomalyNotes,
    );

    bool success = false;
    await result.fold(
      onSuccess: (_) {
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
  // Alertes
  // =========================================================================

  Future<void> loadAlerts() async {
    final result = await _repository.getAlerts();

    await result.fold(
      onSuccess: (alerts) {
        _alerts = alerts;
      },
      onError: (_) {
        _alerts = null;
      },
    );

    notifyListeners();
  }

  // =========================================================================
  // Helpers
  // =========================================================================

  void clearCurrentItem() {
    _currentItem = null;
    _detailState = ViewState.initial;
    _detailFailure = null;
    notifyListeners();
  }

  void clearActionFailure() {
    _actionFailure = null;
    notifyListeners();
  }
}