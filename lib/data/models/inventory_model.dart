import 'package:flutter/material.dart';

import 'package:vetcompagnon/core/theme/app_colors.dart';

class InventoryItem {
  final String id;
  final String name;
  final String? description;
  final String? category;
  final String? categoryId;
  final String? supplierId;
  final String? barcode;
  final String? unit;
  final double quantity;
  final double? purchasePrice;
  final double? salePrice;
  final double? alertThreshold;
  final String? expiryDate;
  final String status;
  final bool isLowStock;

  const InventoryItem({
    required this.id,
    required this.name,
    this.description,
    this.category,
    this.categoryId,
    this.supplierId,
    this.barcode,
    this.unit,
    required this.quantity,
    this.purchasePrice,
    this.salePrice,
    this.alertThreshold,
    this.expiryDate,
    this.status = 'ACTIVE',
    this.isLowStock = false,
  });

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      category: json['category'],
      categoryId: json['category_id'],
      supplierId: json['supplier_id'],
      barcode: json['barcode'],
      unit: json['unit'],
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      purchasePrice: (json['purchase_price'] as num?)?.toDouble(),
      salePrice: (json['sale_price'] as num?)?.toDouble(),
      alertThreshold: (json['alert_threshold'] as num?)?.toDouble(),
      expiryDate: json['expiry_date'],
      status: json['status'] ?? 'ACTIVE',
      isLowStock: json['is_low_stock'] ?? false,
    );
  }

  Color get statusColor => status == 'ACTIVE' ? AppColors.statusActive : AppColors.statusCanceled;
  String get statusLabel => status == 'ACTIVE' ? 'Actif' : 'Archivé';
}

class InventoryCategory {
  final String id;
  final String nameFr;
  final String? nameEn;

  const InventoryCategory({required this.id, required this.nameFr, this.nameEn});

  factory InventoryCategory.fromJson(Map<String, dynamic> json) {
    return InventoryCategory(
      id: json['id'] ?? '',
      nameFr: json['name_fr'] ?? '',
      nameEn: json['name_en'],
    );
  }
}

class StockMovement {
  final String id;
  final String movementType; // IN, OUT
  final double quantity;
  final String? reason;
  final String? notes;
  final double? newQuantity;
  final String? performedByName;
  final String? createdAt;

  const StockMovement({
    required this.id,
    required this.movementType,
    required this.quantity,
    this.reason,
    this.notes,
    this.newQuantity,
    this.performedByName,
    this.createdAt,
  });

  factory StockMovement.fromJson(Map<String, dynamic> json) {
    final by = json['performed_by'];
    return StockMovement(
      id: json['id'] ?? '',
      movementType: json['movement_type'] ?? 'IN',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      reason: json['reason'],
      notes: json['notes'],
      newQuantity: (json['new_quantity'] as num?)?.toDouble(),
      performedByName: by is Map ? '${by['first_name'] ?? ''}' : null,
      createdAt: json['created_at'],
    );
  }

  bool get isIn => movementType == 'IN';
  Color get typeColor => isIn ? AppColors.statusActive : AppColors.statusUrgent;
}

class SaleModel {
  final String id;
  final String? itemName;
  final double quantitySold;
  final double amountPaid;
  final bool hasAnomalyFlag;
  final String? anomalyNotes;
  final String? sellerName;
  final String? date;

  const SaleModel({
    required this.id,
    this.itemName,
    required this.quantitySold,
    required this.amountPaid,
    this.hasAnomalyFlag = false,
    this.anomalyNotes,
    this.sellerName,
    this.date,
  });

  factory SaleModel.fromJson(Map<String, dynamic> json) {
    final item = json['item'];
    final seller = json['seller'];
    return SaleModel(
      id: json['id'] ?? '',
      itemName: item is Map ? item['name']?.toString() : null,
      quantitySold: (json['quantity_sold'] as num?)?.toDouble() ?? 0,
      amountPaid: (json['amount_paid'] as num?)?.toDouble() ?? 0,
      hasAnomalyFlag: json['has_anomaly_flag'] ?? false,
      anomalyNotes: json['anomaly_notes'],
      sellerName: seller is Map ? '${seller['first_name'] ?? ''} ${seller['last_name'] ?? ''}'.trim() : null,
      date: json['date'],
    );
  }
}
