import 'package:dio/dio.dart';

import 'package:vetcompagnon/config/app_config.dart';
import 'package:vetcompagnon/core/constants/api_endpoints.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/inventory_model.dart';

class InventoryRepository {
  final Dio _dio;
  InventoryRepository(this._dio);

  String _url(String e) => '${AppConfig.baseUrl}${AppConfig.apiPrefix}$e';
  String _id(String e, String id) => e.replaceAll('{id}', id);

  String _msg(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) return data['message'];
    return e.message ?? fallback;
  }

  /// GET /clinic/inventory?status=&q=&low_stock=
  Future<Result<List<InventoryItem>>> getItems({String? status, String? search, bool? lowStock}) async {
    try {
      final qp = <String, dynamic>{};
      if (status != null) qp['status'] = status;
      if (search != null && search.isNotEmpty) qp['q'] = search;
      if (lowStock == true) qp['low_stock'] = 'true';
      final res = await _dio.get(_url(ApiEndpoints.inventory), queryParameters: qp.isNotEmpty ? qp : null);
      final data = res.data['data'];
      final list = data is Map ? (data['items'] as List? ?? []) : (data as List? ?? []);
      return Result.success(list.map((e) => InventoryItem.fromJson(e as Map<String, dynamic>)).toList());
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur'), e.response?.statusCode);
    }
  }

  /// GET /clinic/inventory/categories
  Future<Result<List<InventoryCategory>>> getCategories() async {
    try {
      final res = await _dio.get(_url(ApiEndpoints.inventoryCategories));
      final list = (res.data['data']['categories'] as List? ?? []);
      return Result.success(list.map((e) => InventoryCategory.fromJson(e as Map<String, dynamic>)).toList());
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur'), e.response?.statusCode);
    }
  }

  /// POST /clinic/inventory
  Future<Result<InventoryItem>> createItem(Map<String, dynamic> body) async {
    try {
      final res = await _dio.post(_url(ApiEndpoints.createInventoryItem), data: body);
      final item = res.data['data'] is Map ? res.data['data']['item'] ?? res.data['data'] : res.data['data'];
      return Result.success(InventoryItem.fromJson(item as Map<String, dynamic>));
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur création'), e.response?.statusCode);
    }
  }

  /// PATCH /clinic/inventory/{id}
  Future<Result<InventoryItem>> updateItem(String id, Map<String, dynamic> body) async {
    try {
      final res = await _dio.patch(_url(_id(ApiEndpoints.updateInventoryItem, id)), data: body);
      final item = res.data['data'] is Map ? res.data['data']['item'] ?? res.data['data'] : res.data['data'];
      return Result.success(InventoryItem.fromJson(item as Map<String, dynamic>));
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur'), e.response?.statusCode);
    }
  }

  /// PATCH /clinic/inventory/{id}/archive
  Future<Result<void>> archiveItem(String id) async {
    try {
      await _dio.patch(_url(_id(ApiEndpoints.archiveInventoryItem, id)));
      return Result.success(null);
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur'), e.response?.statusCode);
    }
  }

  /// POST /clinic/inventory/{id}/adjustments
  Future<Result<void>> adjustStock(String id, {required String movementType, required double quantity, required String reason, String? notes}) async {
    try {
      await _dio.post(_url(_id(ApiEndpoints.inventoryAdjustments, id)), data: {
        'movement_type': movementType,
        'quantity': quantity,
        'reason': reason,
        if (notes != null) 'notes': notes,
      });
      return Result.success(null);
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur'), e.response?.statusCode);
    }
  }

  /// GET /clinic/inventory/{id}/movements
  Future<Result<List<StockMovement>>> getMovements(String id) async {
    try {
      final res = await _dio.get(_url(_id(ApiEndpoints.inventoryMovements, id)));
      final list = (res.data['data']['movements'] as List? ?? []);
      return Result.success(list.map((e) => StockMovement.fromJson(e as Map<String, dynamic>)).toList());
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur'), e.response?.statusCode);
    }
  }

  /// GET /clinic/inventory/alerts
  Future<Result<Map<String, dynamic>>> getAlerts() async {
    try {
      final res = await _dio.get(_url(ApiEndpoints.inventoryAlerts));
      return Result.success(res.data['data'] is Map ? Map<String, dynamic>.from(res.data['data']) : {});
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur'), e.response?.statusCode);
    }
  }

  /// POST /clinic/sales
  Future<Result<SaleModel>> recordSale({required String itemId, required double quantitySold, required double amountPaid, String? clientId, String? animalId}) async {
    try {
      final res = await _dio.post(_url(ApiEndpoints.sales), data: {
        'item_id': itemId,
        'quantity_sold': quantitySold,
        'amount_paid': amountPaid,
        if (clientId != null) 'client_id': clientId,
        if (animalId != null) 'animal_id': animalId,
      });
      final sale = res.data['data'] is Map ? res.data['data']['sale'] ?? res.data['data'] : res.data['data'];
      return Result.success(SaleModel.fromJson(sale as Map<String, dynamic>));
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur vente'), e.response?.statusCode);
    }
  }

  /// GET /clinic/sales
  Future<Result<List<SaleModel>>> getSales() async {
    try {
      final res = await _dio.get(_url(ApiEndpoints.sales));
      final list = (res.data['data']['sales'] as List? ?? []);
      return Result.success(list.map((e) => SaleModel.fromJson(e as Map<String, dynamic>)).toList());
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur'), e.response?.statusCode);
    }
  }
}
