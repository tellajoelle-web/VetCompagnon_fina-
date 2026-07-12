/// Repository de gestion de l'inventaire (stock, mouvements, ventes).
library;

import 'package:dio/dio.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/result.dart';
import '../models/api_response_model.dart';
import '../models/inventory_model.dart';

/// Repository de gestion de l'inventaire.
class InventoryRepository {
  final ApiClient _apiClient;

  InventoryRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  // =========================================================================
  // 📦 Catalogue des produits
  // =========================================================================

  /// Liste les produits du stock.
  Future<Result<List<InventoryItemModel>>> listItems({
    String? status,
    String? category,
    bool? lowStock,
    String? search,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.clinicInventory,
        queryParameters: {
          if (status != null) 'status': status,
          if (category != null) 'category': category,
          if (lowStock != null) 'low_stock': lowStock,
          if (search != null) 'q': search,
        },
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final items = (data['items'] as List<dynamic>?)
          ?.map(
            (e) => InventoryItemModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [];

      return Result.success(items);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Détail d'un produit.
  Future<Result<InventoryItemModel>> getItem(String id) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.clinicInventoryDetail(id),
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final itemData = data['item'] as Map<String, dynamic>? ?? {};
      return Result.success(InventoryItemModel.fromJson(itemData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Ajoute un produit au stock.
  Future<Result<InventoryItemModel>> createItem(
      InventoryItemFormData data,
      ) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.clinicInventory,
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final itemData = responseData['item'] as Map<String, dynamic>? ?? {};
      return Result.success(InventoryItemModel.fromJson(itemData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Modifie un produit.
  Future<Result<InventoryItemModel>> updateItem({
    required String id,
    required InventoryItemFormData data,
  }) async {
    try {
      final response = await _apiClient.patch<Map<String, dynamic>>(
        ApiEndpoints.clinicInventoryDetail(id),
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final itemData = responseData['item'] as Map<String, dynamic>? ?? {};
      return Result.success(InventoryItemModel.fromJson(itemData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Archive un produit.
  Future<Result<void>> archiveItem(String id) async {
    try {
      await _apiClient.patch(ApiEndpoints.clinicInventoryArchive(id));
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 🏷️ Catégories
  // =========================================================================

  /// Liste les catégories d'inventaire.
  Future<Result<List<InventoryCategoryModel>>> listCategories() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.clinicInventoryCategories,
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final categories = (data['categories'] as List<dynamic>?)
          ?.map(
            (e) =>
            InventoryCategoryModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [];

      return Result.success(categories);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 📚 Catalogue de référence
  // =========================================================================

  /// Recherche dans le catalogue de référence (paginé).
  Future<Result<PaginatedResponse<ReferenceProductModel>>>
  searchReferenceProducts({
    String? search,
    String? categoryId,
    bool? all,
    int? page,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.clinicInventoryReference,
        queryParameters: {
          if (search != null) 'q': search,
          if (categoryId != null) 'category_id': categoryId,
          if (all != null) 'all': all,
          if (page != null) 'page': page,
        },
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final products = (data['data'] as List<dynamic>?)
          ?.map(
            (e) =>
            ReferenceProductModel.fromJson(e as Map<String, dynamic>),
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
          data: products,
          pagination: pagination,
        ),
      );
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Importe un produit de référence (unitaire).
  Future<Result<InventoryItemModel>> importReferenceProduct({
    required String referenceId,
    double? purchasePrice,
    double? salePrice,
    double? alertThreshold,
    String? supplierId,
    String? barcode,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.clinicInventoryReferenceImport(referenceId),
        data: {
          if (purchasePrice != null) 'purchase_price': purchasePrice,
          if (salePrice != null) 'sale_price': salePrice,
          if (alertThreshold != null) 'alert_threshold': alertThreshold,
          if (supplierId != null) 'supplier_id': supplierId,
          if (barcode != null) 'barcode': barcode,
        },
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final itemData = responseData['item'] as Map<String, dynamic>? ?? {};
      return Result.success(InventoryItemModel.fromJson(itemData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Importe des produits de référence en masse.
  Future<Result<List<InventoryItemModel>>> importReferenceProductsBulk({
    required List<String> referenceProductIds,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.clinicInventoryReferenceImportBulk,
        data: {'reference_product_ids': referenceProductIds},
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final items = (responseData['items'] as List<dynamic>?)
          ?.map(
            (e) => InventoryItemModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [];

      return Result.success(items);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 📊 Mouvements de stock
  // =========================================================================

  /// Enregistre un ajustement manuel (IN ou OUT).
  Future<Result<StockMovementModel>> recordAdjustment({
    required String itemId,
    required StockAdjustmentFormData data,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.clinicInventoryAdjustments(itemId),
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final movementData =
          responseData['movement'] as Map<String, dynamic>? ?? {};
      return Result.success(StockMovementModel.fromJson(movementData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Historique des mouvements d'un produit.
  Future<Result<List<StockMovementModel>>> listMovements({
    required String itemId,
    String? movementType,
    String? from,
    String? to,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.clinicInventoryMovements(itemId),
        queryParameters: {
          if (movementType != null) 'movement_type': movementType,
          if (from != null) 'from': from,
          if (to != null) 'to': to,
        },
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final movements = (data['movements'] as List<dynamic>?)
          ?.map(
            (e) => StockMovementModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [];

      return Result.success(movements);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 🛒 Ventes au comptoir
  // =========================================================================

  /// Déclare une vente (VET/SUPERVISOR/SELLER).
  Future<Result<ClinicSaleModel>> createSale(ClinicSaleFormData data) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.clinicSales,
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final saleData = responseData['sale'] as Map<String, dynamic>? ?? {};
      return Result.success(ClinicSaleModel.fromJson(saleData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Liste les ventes de la clinique.
  Future<Result<List<ClinicSaleModel>>> listSales({
    String? sellerId,
    String? itemId,
    String? from,
    String? to,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.clinicSales,
        queryParameters: {
          if (sellerId != null) 'seller_id': sellerId,
          if (itemId != null) 'item_id': itemId,
          if (from != null) 'from': from,
          if (to != null) 'to': to,
        },
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final sales = (data['sales'] as List<dynamic>?)
          ?.map(
            (e) => ClinicSaleModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [];

      return Result.success(sales);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Signale une anomalie sur une vente.
  Future<Result<void>> flagSaleAnomaly({
    required String saleId,
    required String anomalyNotes,
  }) async {
    try {
      await _apiClient.patch(
        ApiEndpoints.clinicSalesFlagAnomaly(saleId),
        data: {'anomaly_notes': anomalyNotes},
      );
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 🔔 Alertes
  // =========================================================================

  /// Récupère le tableau de bord des alertes de stock.
  Future<Result<StockAlertsModel>> getAlerts() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.clinicInventoryAlerts,
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(StockAlertsModel.fromJson(data));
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