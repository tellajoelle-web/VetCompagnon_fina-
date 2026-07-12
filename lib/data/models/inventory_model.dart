/// Modèles pour le module Inventaire (stock, mouvements, ventes).
library;

import 'package:equatable/equatable.dart';

import 'summary_models.dart';
//import 'user_model.dart';

// =============================================================================
// Enums
// =============================================================================

/// Statut d'un produit d'inventaire.
enum InventoryItemStatus {
  active('ACTIVE'),
  archived('ARCHIVED');

  final String value;
  const InventoryItemStatus(this.value);

  static InventoryItemStatus fromString(String? value) {
    return InventoryItemStatus.values.firstWhere(
          (status) => status.value == value?.toUpperCase(),
      orElse: () => InventoryItemStatus.active,
    );
  }
}

/// Type de mouvement de stock.
enum MovementType {
  inStock('IN'),
  outStock('OUT');

  final String value;
  const MovementType(this.value);

  static MovementType fromString(String? value) {
    return MovementType.values.firstWhere(
          (type) => type.value == value?.toUpperCase(),
      orElse: () => MovementType.inStock,
    );
  }
}

/// Raison d'un mouvement de stock.
enum MovementReason {
  purchase('PURCHASE'),
  manualAdjustment('MANUAL_ADJUSTMENT'),
  sale('SALE'),
  internalUse('INTERNAL_USE'),
  loss('LOSS'),
  expiry('EXPIRY');

  final String value;
  const MovementReason(this.value);

  static MovementReason fromString(String? value) {
    return MovementReason.values.firstWhere(
          (reason) => reason.value == value?.toUpperCase(),
      orElse: () => MovementReason.manualAdjustment,
    );
  }
}

// =============================================================================
// Modèles
// =============================================================================

/// Catégorie d'inventaire.
class InventoryCategoryModel extends Equatable {
  final String id;
  final String nameFr;
  final String nameEn;

  const InventoryCategoryModel({
    required this.id,
    required this.nameFr,
    required this.nameEn,
  });

  factory InventoryCategoryModel.fromJson(Map<String, dynamic> json) {
    return InventoryCategoryModel(
      id: json['id'] as String,
      nameFr: json['name_fr'] as String,
      nameEn: json['name_en'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_fr': nameFr,
      'name_en': nameEn,
    };
  }

  @override
  List<Object?> get props => [id, nameFr, nameEn];
}

/// Lot de produit.
class InventoryLotModel extends Equatable {
  final String id;
  final String batchNumber;
  final double quantity;
  final String? expiryDate;

  const InventoryLotModel({
    required this.id,
    required this.batchNumber,
    required this.quantity,
    this.expiryDate,
  });

  factory InventoryLotModel.fromJson(Map<String, dynamic> json) {
    return InventoryLotModel(
      id: json['id'] as String,
      batchNumber: json['batch_number'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      expiryDate: json['expiry_date'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'batch_number': batchNumber,
      'quantity': quantity,
      if (expiryDate != null) 'expiry_date': expiryDate,
    };
  }

  @override
  List<Object?> get props => [id, batchNumber, quantity, expiryDate];
}

/// Produit d'inventaire complet.
class InventoryItemModel extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String? category;
  final String? categoryId;
  final InventoryCategoryModel? categoryDetails;
  final String? supplierId;
  final Map<String, dynamic>? supplierDetails;
  final String? barcode;
  final String? unit;
  final double quantity;
  final double? purchasePrice;
  final double? salePrice;
  final String? packagingType;
  final double? packagingPrice;
  final double? packagingContent;
  final String? unitType;
  final double? unitPrice;
  final double? alertThreshold;
  final String? expiryDate;
  final String status;
  final bool isLowStock;
  final DateTime? createdAt;
  final List<InventoryLotModel> lots;
  final List<StockMovementModel> recentMovements;

  const InventoryItemModel({
    required this.id,
    required this.name,
    this.description,
    this.category,
    this.categoryId,
    this.categoryDetails,
    this.supplierId,
    this.supplierDetails,
    this.barcode,
    this.unit,
    required this.quantity,
    this.purchasePrice,
    this.salePrice,
    this.packagingType,
    this.packagingPrice,
    this.packagingContent,
    this.unitType,
    this.unitPrice,
    this.alertThreshold,
    this.expiryDate,
    required this.status,
    this.isLowStock = false,
    this.createdAt,
    this.lots = const [],
    this.recentMovements = const [],
  });

  factory InventoryItemModel.fromJson(Map<String, dynamic> json) {
    return InventoryItemModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      category: json['category'] as String?,
      categoryId: json['category_id'] as String?,
      categoryDetails: json['category_details'] != null
          ? InventoryCategoryModel.fromJson(
        json['category_details'] as Map<String, dynamic>,
      )
          : null,
      supplierId: json['supplier_id'] as String?,
      supplierDetails: json['supplier_details'] as Map<String, dynamic>?,
      barcode: json['barcode'] as String?,
      unit: json['unit'] as String?,
      quantity: (json['quantity'] as num).toDouble(),
      purchasePrice: (json['purchase_price'] as num?)?.toDouble(),
      salePrice: (json['sale_price'] as num?)?.toDouble(),
      packagingType: json['packaging_type'] as String?,
      packagingPrice: (json['packaging_price'] as num?)?.toDouble(),
      packagingContent: (json['packaging_content'] as num?)?.toDouble(),
      unitType: json['unit_type'] as String?,
      unitPrice: (json['unit_price'] as num?)?.toDouble(),
      alertThreshold: (json['alert_threshold'] as num?)?.toDouble(),
      expiryDate: json['expiry_date'] as String?,
      status: json['status'] as String? ?? 'ACTIVE',
      isLowStock: json['is_low_stock'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      lots: (json['lots'] as List<dynamic>?)
          ?.map(
            (e) => InventoryLotModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [],
      recentMovements: (json['recent_movements'] as List<dynamic>?)
          ?.map(
            (e) => StockMovementModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (categoryId != null) 'category_id': categoryId,
      if (categoryDetails != null) 'category_details': categoryDetails!.toJson(),
      if (supplierId != null) 'supplier_id': supplierId,
      if (supplierDetails != null) 'supplier_details': supplierDetails,
      if (barcode != null) 'barcode': barcode,
      if (unit != null) 'unit': unit,
      'quantity': quantity,
      if (purchasePrice != null) 'purchase_price': purchasePrice,
      if (salePrice != null) 'sale_price': salePrice,
      if (packagingType != null) 'packaging_type': packagingType,
      if (packagingPrice != null) 'packaging_price': packagingPrice,
      if (packagingContent != null) 'packaging_content': packagingContent,
      if (unitType != null) 'unit_type': unitType,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (alertThreshold != null) 'alert_threshold': alertThreshold,
      if (expiryDate != null) 'expiry_date': expiryDate,
      'status': status,
      'is_low_stock': isLowStock,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      'lots': lots.map((e) => e.toJson()).toList(),
      'recent_movements': recentMovements.map((e) => e.toJson()).toList(),
    };
  }

  InventoryItemModel copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    String? categoryId,
    InventoryCategoryModel? categoryDetails,
    String? supplierId,
    Map<String, dynamic>? supplierDetails,
    String? barcode,
    String? unit,
    double? quantity,
    double? purchasePrice,
    double? salePrice,
    String? packagingType,
    double? packagingPrice,
    double? packagingContent,
    String? unitType,
    double? unitPrice,
    double? alertThreshold,
    String? expiryDate,
    String? status,
    bool? isLowStock,
    DateTime? createdAt,
    List<InventoryLotModel>? lots,
    List<StockMovementModel>? recentMovements,
  }) {
    return InventoryItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      categoryId: categoryId ?? this.categoryId,
      categoryDetails: categoryDetails ?? this.categoryDetails,
      supplierId: supplierId ?? this.supplierId,
      supplierDetails: supplierDetails ?? this.supplierDetails,
      barcode: barcode ?? this.barcode,
      unit: unit ?? this.unit,
      quantity: quantity ?? this.quantity,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      salePrice: salePrice ?? this.salePrice,
      packagingType: packagingType ?? this.packagingType,
      packagingPrice: packagingPrice ?? this.packagingPrice,
      packagingContent: packagingContent ?? this.packagingContent,
      unitType: unitType ?? this.unitType,
      unitPrice: unitPrice ?? this.unitPrice,
      alertThreshold: alertThreshold ?? this.alertThreshold,
      expiryDate: expiryDate ?? this.expiryDate,
      status: status ?? this.status,
      isLowStock: isLowStock ?? this.isLowStock,
      createdAt: createdAt ?? this.createdAt,
      lots: lots ?? this.lots,
      recentMovements: recentMovements ?? this.recentMovements,
    );
  }

  InventoryItemStatus get statusEnum => InventoryItemStatus.fromString(status);

  bool get isActive => status == 'ACTIVE';

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    category,
    categoryId,
    categoryDetails,
    supplierId,
    supplierDetails,
    barcode,
    unit,
    quantity,
    purchasePrice,
    salePrice,
    packagingType,
    packagingPrice,
    packagingContent,
    unitType,
    unitPrice,
    alertThreshold,
    expiryDate,
    status,
    isLowStock,
    createdAt,
    lots,
    recentMovements,
  ];
}

/// Résumé d'un produit (pour listes).
class InventoryItemSummaryModel extends Equatable {
  final String id;
  final String name;
  final double quantity;
  final String? unit;
  final double? salePrice;

  const InventoryItemSummaryModel({
    required this.id,
    required this.name,
    required this.quantity,
    this.unit,
    this.salePrice,
  });

  factory InventoryItemSummaryModel.fromJson(Map<String, dynamic> json) {
    return InventoryItemSummaryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String?,
      salePrice: (json['sale_price'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      if (unit != null) 'unit': unit,
      if (salePrice != null) 'sale_price': salePrice,
    };
  }

  @override
  List<Object?> get props => [id, name, quantity, unit, salePrice];
}

/// Mouvement de stock.
class StockMovementModel extends Equatable {
  final String id;
  final String movementType;
  final double quantity;
  final String reason;
  final String? notes;
  final double? newQuantity;
  final UserSummaryModel? performedBy;
  final DateTime createdAt;

  const StockMovementModel({
    required this.id,
    required this.movementType,
    required this.quantity,
    required this.reason,
    this.notes,
    this.newQuantity,
    this.performedBy,
    required this.createdAt,
  });

  factory StockMovementModel.fromJson(Map<String, dynamic> json) {
    return StockMovementModel(
      id: json['id'] as String,
      movementType: json['movement_type'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      reason: json['reason'] as String,
      notes: json['notes'] as String?,
      newQuantity: (json['new_quantity'] as num?)?.toDouble(),
      performedBy: json['performed_by'] != null
          ? UserSummaryModel.fromJson(
        json['performed_by'] as Map<String, dynamic>,
      )
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'movement_type': movementType,
      'quantity': quantity,
      'reason': reason,
      if (notes != null) 'notes': notes,
      if (newQuantity != null) 'new_quantity': newQuantity,
      if (performedBy != null) 'performed_by': performedBy!.toJson(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  MovementType get movementTypeEnum => MovementType.fromString(movementType);
  MovementReason get reasonEnum => MovementReason.fromString(reason);

  bool get isIn => movementType == 'IN';
  bool get isOut => movementType == 'OUT';

  @override
  List<Object?> get props =>
      [id, movementType, quantity, reason, notes, newQuantity, performedBy, createdAt];
}

/// Produit du catalogue de référence.
class ReferenceProductModel extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String? barcode;
  final String? packagingType;
  final double? packagingContent;
  final String? unitType;
  final String? unit;
  final InventoryCategoryModel? category;

  const ReferenceProductModel({
    required this.id,
    required this.name,
    this.description,
    this.barcode,
    this.packagingType,
    this.packagingContent,
    this.unitType,
    this.unit,
    this.category,
  });

  factory ReferenceProductModel.fromJson(Map<String, dynamic> json) {
    return ReferenceProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      barcode: json['barcode'] as String?,
      packagingType: json['packaging_type'] as String?,
      packagingContent: (json['packaging_content'] as num?)?.toDouble(),
      unitType: json['unit_type'] as String?,
      unit: json['unit'] as String?,
      category: json['category'] != null
          ? InventoryCategoryModel.fromJson(
        json['category'] as Map<String, dynamic>,
      )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (description != null) 'description': description,
      if (barcode != null) 'barcode': barcode,
      if (packagingType != null) 'packaging_type': packagingType,
      if (packagingContent != null) 'packaging_content': packagingContent,
      if (unitType != null) 'unit_type': unitType,
      if (unit != null) 'unit': unit,
      if (category != null) 'category': category!.toJson(),
    };
  }

  @override
  List<Object?> get props =>
      [id, name, description, barcode, packagingType, packagingContent, unitType, unit, category];
}

/// Vente au comptoir.
class ClinicSaleModel extends Equatable {
  final String id;
  final InventoryItemSummaryModel? item;
  final double quantitySold;
  final double amountPaid;
  final bool hasAnomalyFlag;
  final String? anomalyNotes;
  final UserSummaryModel? seller;
  final DateTime date;

  const ClinicSaleModel({
    required this.id,
    this.item,
    required this.quantitySold,
    required this.amountPaid,
    this.hasAnomalyFlag = false,
    this.anomalyNotes,
    this.seller,
    required this.date,
  });

  factory ClinicSaleModel.fromJson(Map<String, dynamic> json) {
    return ClinicSaleModel(
      id: json['id'] as String,
      item: json['item'] != null
          ? InventoryItemSummaryModel.fromJson(
        json['item'] as Map<String, dynamic>,
      )
          : null,
      quantitySold: (json['quantity_sold'] as num).toDouble(),
      amountPaid: (json['amount_paid'] as num).toDouble(),
      hasAnomalyFlag: json['has_anomaly_flag'] as bool? ?? false,
      anomalyNotes: json['anomaly_notes'] as String?,
      seller: json['seller'] != null
          ? UserSummaryModel.fromJson(json['seller'] as Map<String, dynamic>)
          : null,
      date: DateTime.parse(json['date'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (item != null) 'item': item!.toJson(),
      'quantity_sold': quantitySold,
      'amount_paid': amountPaid,
      'has_anomaly_flag': hasAnomalyFlag,
      if (anomalyNotes != null) 'anomaly_notes': anomalyNotes,
      if (seller != null) 'seller': seller!.toJson(),
      'date': date.toIso8601String(),
    };
  }

  @override
  List<Object?> get props =>
      [id, item, quantitySold, amountPaid, hasAnomalyFlag, anomalyNotes, seller, date];
}

/// Alerte de stock (produit en rupture ou proche péremption).
class StockAlertModel extends Equatable {
  final String id;
  final String name;
  final double quantity;
  final double? alertThreshold;
  final String? unit;
  final String? expiryDate;
  final int? daysUntilExpiry;

  const StockAlertModel({
    required this.id,
    required this.name,
    required this.quantity,
    this.alertThreshold,
    this.unit,
    this.expiryDate,
    this.daysUntilExpiry,
  });

  factory StockAlertModel.fromJson(Map<String, dynamic> json) {
    return StockAlertModel(
      id: json['id'] as String,
      name: json['name'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      alertThreshold: (json['alert_threshold'] as num?)?.toDouble(),
      unit: json['unit'] as String?,
      expiryDate: json['expiry_date'] as String?,
      daysUntilExpiry: json['days_until_expiry'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      if (alertThreshold != null) 'alert_threshold': alertThreshold,
      if (unit != null) 'unit': unit,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (daysUntilExpiry != null) 'days_until_expiry': daysUntilExpiry,
    };
  }

  @override
  List<Object?> get props =>
      [id, name, quantity, alertThreshold, unit, expiryDate, daysUntilExpiry];
}

/// Tableau de bord des alertes de stock.
class StockAlertsModel extends Equatable {
  final List<StockAlertModel> lowStock;
  final List<StockAlertModel> expiringSoon;

  const StockAlertsModel({
    required this.lowStock,
    required this.expiringSoon,
  });

  factory StockAlertsModel.fromJson(Map<String, dynamic> json) {
    return StockAlertsModel(
      lowStock: (json['low_stock'] as List<dynamic>)
          .map((e) => StockAlertModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      expiringSoon: (json['expiring_soon'] as List<dynamic>)
          .map((e) => StockAlertModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [lowStock, expiringSoon];
}

// =============================================================================
// Form Data
// =============================================================================

/// Données pour créer un produit d'inventaire.
class InventoryItemFormData extends Equatable {
  final String name;
  final String? description;
  final String? category;
  final String categoryId;
  final String? supplierId;
  final String? barcode;
  final String? unit;
  final double? initialQuantity;
  final double? purchasePrice;
  final double? salePrice;
  final String? packagingType;
  final double? packagingPrice;
  final double? packagingContent;
  final String? unitType;
  final double? unitPrice;
  final double? alertThreshold;
  final String? expiryDate;
  final List<InventoryLotFormData>? lots;

  const InventoryItemFormData({
    required this.name,
    this.description,
    this.category,
    required this.categoryId,
    this.supplierId,
    this.barcode,
    this.unit,
    this.initialQuantity,
    this.purchasePrice,
    this.salePrice,
    this.packagingType,
    this.packagingPrice,
    this.packagingContent,
    this.unitType,
    this.unitPrice,
    this.alertThreshold,
    this.expiryDate,
    this.lots,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      'category_id': categoryId,
      if (supplierId != null) 'supplier_id': supplierId,
      if (barcode != null) 'barcode': barcode,
      if (unit != null) 'unit': unit,
      if (initialQuantity != null) 'initial_quantity': initialQuantity,
      if (purchasePrice != null) 'purchase_price': purchasePrice,
      if (salePrice != null) 'sale_price': salePrice,
      if (packagingType != null) 'packaging_type': packagingType,
      if (packagingPrice != null) 'packaging_price': packagingPrice,
      if (packagingContent != null) 'packaging_content': packagingContent,
      if (unitType != null) 'unit_type': unitType,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (alertThreshold != null) 'alert_threshold': alertThreshold,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (lots != null) 'lots': lots!.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [
    name,
    description,
    category,
    categoryId,
    supplierId,
    barcode,
    unit,
    initialQuantity,
    purchasePrice,
    salePrice,
    packagingType,
    packagingPrice,
    packagingContent,
    unitType,
    unitPrice,
    alertThreshold,
    expiryDate,
    lots,
  ];
}

/// Données pour un lot.
class InventoryLotFormData extends Equatable {
  final String batchNumber;
  final double quantity;
  final String? expiryDate;

  const InventoryLotFormData({
    required this.batchNumber,
    required this.quantity,
    this.expiryDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'batch_number': batchNumber,
      'quantity': quantity,
      if (expiryDate != null) 'expiry_date': expiryDate,
    };
  }

  @override
  List<Object?> get props => [batchNumber, quantity, expiryDate];
}

/// Données pour un ajustement de stock.
class StockAdjustmentFormData extends Equatable {
  final String movementType;
  final double quantity;
  final String reason;
  final String? notes;

  const StockAdjustmentFormData({
    required this.movementType,
    required this.quantity,
    required this.reason,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'movement_type': movementType,
      'quantity': quantity,
      'reason': reason,
      if (notes != null) 'notes': notes,
    };
  }

  @override
  List<Object?> get props => [movementType, quantity, reason, notes];
}

/// Données pour une vente.
class ClinicSaleFormData extends Equatable {
  final String itemId;
  final double quantitySold;
  final double amountPaid;
  final String? clientId;
  final String? animalId;
  final String? date;

  const ClinicSaleFormData({
    required this.itemId,
    required this.quantitySold,
    required this.amountPaid,
    this.clientId,
    this.animalId,
    this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'item_id': itemId,
      'quantity_sold': quantitySold,
      'amount_paid': amountPaid,
      if (clientId != null) 'client_id': clientId,
      if (animalId != null) 'animal_id': animalId,
      if (date != null) 'date': date,
    };
  }

  @override
  List<Object?> get props =>
      [itemId, quantitySold, amountPaid, clientId, animalId, date];
}