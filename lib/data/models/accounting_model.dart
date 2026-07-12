/// Modèles pour le module Comptabilité (factures, devis, dépenses, dashboard).
library;

import 'package:equatable/equatable.dart';

import 'summary_models.dart';
//import 'user_model.dart';

// =============================================================================
// Enums
// =============================================================================

/// Type de document comptable.
enum DocumentType {
  invoice('INVOICE'),
  quote('QUOTE');

  final String value;
  const DocumentType(this.value);

  static DocumentType fromString(String? value) {
    return DocumentType.values.firstWhere(
          (type) => type.value == value?.toUpperCase(),
      orElse: () => DocumentType.invoice,
    );
  }
}

/// Statut d'un document comptable.
enum DocumentStatus {
  draft('DRAFT'),
  validated('VALIDATED'),
  paid('PAID'),
  cancelled('CANCELLED');

  final String value;
  const DocumentStatus(this.value);

  static DocumentStatus fromString(String? value) {
    return DocumentStatus.values.firstWhere(
          (status) => status.value == value?.toUpperCase(),
      orElse: () => DocumentStatus.draft,
    );
  }
}

/// Source de création d'un document.
enum DocumentSource {
  manual('MANUAL'),
  medicalAct('MEDICAL_ACT'),
  prescription('PRESCRIPTION'),
  pharmacySale('PHARMACY_SALE');

  final String value;
  const DocumentSource(this.value);

  static DocumentSource fromString(String? value) {
    return DocumentSource.values.firstWhere(
          (source) => source.value == value?.toUpperCase(),
      orElse: () => DocumentSource.manual,
    );
  }
}

/// Méthode de paiement.
enum PaymentMethod {
  cash('CASH'),
  card('CARD'),
  transfer('TRANSFER'),
  mobileMoney('MOBILE_MONEY');

  final String value;
  const PaymentMethod(this.value);

  static PaymentMethod fromString(String? value) {
    return PaymentMethod.values.firstWhere(
          (method) => method.value == value?.toUpperCase(),
      orElse: () => PaymentMethod.cash,
    );
  }
}

/// Statut d'une dépense.
enum ExpenseStatus {
  paid('PAID'),
  pending('PENDING'),
  partial('PARTIAL'),
  overdue('OVERDUE');

  final String value;
  const ExpenseStatus(this.value);

  static ExpenseStatus fromString(String? value) {
    return ExpenseStatus.values.firstWhere(
          (status) => status.value == value?.toUpperCase(),
      orElse: () => ExpenseStatus.pending,
    );
  }
}

/// Catégorie de dépense.
enum ExpenseCategory {
  transport('TRANSPORT'),
  supplies('SUPPLIES'),
  equipment('EQUIPMENT'),
  personnel('PERSONNEL'),
  medications('MEDICATIONS'),
  maintenance('MAINTENANCE'),
  training('TRAINING'),
  other('OTHER');

  final String value;
  const ExpenseCategory(this.value);

  static ExpenseCategory fromString(String? value) {
    return ExpenseCategory.values.firstWhere(
          (category) => category.value == value?.toUpperCase(),
      orElse: () => ExpenseCategory.other,
    );
  }
}

// =============================================================================
// Modèles
// =============================================================================

/// Ligne d'un document comptable.
class AccountingDocumentItemModel extends Equatable {
  final String? id;
  final String description;
  final double quantity;
  final double unitPrice;
  final double taxRate;
  final double totalLine;
  final String? inventoryItemId;

  const AccountingDocumentItemModel({
    this.id,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    this.taxRate = 0.0,
    this.totalLine = 0.0,
    this.inventoryItemId,
  });

  factory AccountingDocumentItemModel.fromJson(Map<String, dynamic> json) {
    return AccountingDocumentItemModel(
      id: json['id'] as String?,
      description: json['description'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0.0,
      taxRate: (json['tax_rate'] as num?)?.toDouble() ?? 0.0,
      totalLine: (json['total_line'] as num?)?.toDouble() ?? 0.0,
      inventoryItemId: json['inventory_item_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'description': description,
      'quantity': quantity,
      'unit_price': unitPrice,
      'tax_rate': taxRate,
      'total_line': totalLine,
      if (inventoryItemId != null) 'inventory_item_id': inventoryItemId,
    };
  }

  @override
  List<Object?> get props =>
      [id, description, quantity, unitPrice, taxRate, totalLine, inventoryItemId];
}

/// Paiement enregistré sur un document.
class AccountingPaymentModel extends Equatable {
  final String id;
  final double amount;
  final String paymentMethod;
  final String? reference;
  final String? recordedBy;
  final DateTime createdAt;

  const AccountingPaymentModel({
    required this.id,
    required this.amount,
    required this.paymentMethod,
    this.reference,
    this.recordedBy,
    required this.createdAt,
  });

  factory AccountingPaymentModel.fromJson(Map<String, dynamic> json) {
    return AccountingPaymentModel(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      paymentMethod: json['payment_method'] as String,
      reference: json['reference'] as String?,
      recordedBy: json['recorded_by'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'payment_method': paymentMethod,
      if (reference != null) 'reference': reference,
      if (recordedBy != null) 'recorded_by': recordedBy,
      'created_at': createdAt.toIso8601String(),
    };
  }

  PaymentMethod get paymentMethodEnum => PaymentMethod.fromString(paymentMethod);

  @override
  List<Object?> get props =>
      [id, amount, paymentMethod, reference, recordedBy, createdAt];
}

/// Résumé d'un document (pour les listes).
class AccountingDocumentSummaryModel extends Equatable {
  final String id;
  final String number;
  final String documentType;
  final String? source;
  final UserSummaryModel? client;
  final AnimalSummaryModel? animal;
  final double totalAmount;
  final double amountPaid;
  final String documentStatus;
  final DateTime issuedAt;

  const AccountingDocumentSummaryModel({
    required this.id,
    required this.number,
    required this.documentType,
    this.source,
    this.client,
    this.animal,
    required this.totalAmount,
    required this.amountPaid,
    required this.documentStatus,
    required this.issuedAt,
  });

  factory AccountingDocumentSummaryModel.fromJson(Map<String, dynamic> json) {
    return AccountingDocumentSummaryModel(
      id: json['id'] as String,
      number: json['number'] as String,
      documentType: json['document_type'] as String,
      source: json['source'] as String?,
      client: json['client'] != null
          ? UserSummaryModel.fromJson(json['client'] as Map<String, dynamic>)
          : null,
      animal: json['animal'] != null
          ? AnimalSummaryModel.fromJson(json['animal'] as Map<String, dynamic>)
          : null,
      totalAmount: (json['total_amount'] as num).toDouble(),
      amountPaid: (json['amount_paid'] as num?)?.toDouble() ?? 0.0,
      documentStatus: json['document_status'] as String,
      issuedAt: DateTime.parse(json['issued_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'number': number,
      'document_type': documentType,
      if (source != null) 'source': source,
      if (client != null) 'client': client!.toJson(),
      if (animal != null) 'animal': animal!.toJson(),
      'total_amount': totalAmount,
      'amount_paid': amountPaid,
      'document_status': documentStatus,
      'issued_at': issuedAt.toIso8601String(),
    };
  }

  DocumentType get documentTypeEnum => DocumentType.fromString(documentType);
  DocumentStatus get documentStatusEnum =>
      DocumentStatus.fromString(documentStatus);
  DocumentSource? get sourceEnum =>
      source != null ? DocumentSource.fromString(source) : null;

  /// Montant restant dû.
  double get amountDue => totalAmount - amountPaid;

  @override
  List<Object?> get props => [
    id,
    number,
    documentType,
    source,
    client,
    animal,
    totalAmount,
    amountPaid,
    documentStatus,
    issuedAt,
  ];
}

/// Document comptable complet (facture ou devis).
class AccountingDocumentModel extends Equatable {
  final String id;
  final String number;
  final String documentType;
  final String documentStatus;
  final String? source;
  final String? cancelReason;
  final DateTime? cancelledAt;
  final UserSummaryModel? client;
  final AnimalSummaryModel? animal;
  final List<AccountingDocumentItemModel> items;
  final List<AccountingPaymentModel> payments;
  final double subtotal;
  final double taxTotal;
  final double totalAmount;
  final double amountPaid;
  final double amountDue;
  final String? notes;
  final DateTime issuedAt;

  const AccountingDocumentModel({
    required this.id,
    required this.number,
    required this.documentType,
    required this.documentStatus,
    this.source,
    this.cancelReason,
    this.cancelledAt,
    this.client,
    this.animal,
    this.items = const [],
    this.payments = const [],
    required this.subtotal,
    required this.taxTotal,
    required this.totalAmount,
    required this.amountPaid,
    required this.amountDue,
    this.notes,
    required this.issuedAt,
  });

  factory AccountingDocumentModel.fromJson(Map<String, dynamic> json) {
    return AccountingDocumentModel(
      id: json['id'] as String,
      number: json['number'] as String,
      documentType: json['document_type'] as String,
      documentStatus: json['document_status'] as String,
      source: json['source'] as String?,
      cancelReason: json['cancel_reason'] as String?,
      cancelledAt: json['cancelled_at'] != null
          ? DateTime.tryParse(json['cancelled_at'] as String)
          : null,
      client: json['client'] != null
          ? UserSummaryModel.fromJson(json['client'] as Map<String, dynamic>)
          : null,
      animal: json['animal'] != null
          ? AnimalSummaryModel.fromJson(json['animal'] as Map<String, dynamic>)
          : null,
      items: (json['items'] as List<dynamic>?)
          ?.map(
            (e) =>
            AccountingDocumentItemModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [],
      payments: (json['payments'] as List<dynamic>?)
          ?.map(
            (e) =>
            AccountingPaymentModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [],
      subtotal: (json['subtotal'] as num).toDouble(),
      taxTotal: (json['tax_total'] as num).toDouble(),
      totalAmount: (json['total_amount'] as num).toDouble(),
      amountPaid: (json['amount_paid'] as num?)?.toDouble() ?? 0.0,
      amountDue: (json['amount_due'] as num?)?.toDouble() ?? 0.0,
      notes: json['notes'] as String?,
      issuedAt: DateTime.parse(json['issued_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'number': number,
      'document_type': documentType,
      'document_status': documentStatus,
      if (source != null) 'source': source,
      if (cancelReason != null) 'cancel_reason': cancelReason,
      if (cancelledAt != null) 'cancelled_at': cancelledAt!.toIso8601String(),
      if (client != null) 'client': client!.toJson(),
      if (animal != null) 'animal': animal!.toJson(),
      'items': items.map((e) => e.toJson()).toList(),
      'payments': payments.map((e) => e.toJson()).toList(),
      'subtotal': subtotal,
      'tax_total': taxTotal,
      'total_amount': totalAmount,
      'amount_paid': amountPaid,
      'amount_due': amountDue,
      if (notes != null) 'notes': notes,
      'issued_at': issuedAt.toIso8601String(),
    };
  }

  AccountingDocumentModel copyWith({
    String? id,
    String? number,
    String? documentType,
    String? documentStatus,
    String? source,
    String? cancelReason,
    DateTime? cancelledAt,
    UserSummaryModel? client,
    AnimalSummaryModel? animal,
    List<AccountingDocumentItemModel>? items,
    List<AccountingPaymentModel>? payments,
    double? subtotal,
    double? taxTotal,
    double? totalAmount,
    double? amountPaid,
    double? amountDue,
    String? notes,
    DateTime? issuedAt,
  }) {
    return AccountingDocumentModel(
      id: id ?? this.id,
      number: number ?? this.number,
      documentType: documentType ?? this.documentType,
      documentStatus: documentStatus ?? this.documentStatus,
      source: source ?? this.source,
      cancelReason: cancelReason ?? this.cancelReason,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      client: client ?? this.client,
      animal: animal ?? this.animal,
      items: items ?? this.items,
      payments: payments ?? this.payments,
      subtotal: subtotal ?? this.subtotal,
      taxTotal: taxTotal ?? this.taxTotal,
      totalAmount: totalAmount ?? this.totalAmount,
      amountPaid: amountPaid ?? this.amountPaid,
      amountDue: amountDue ?? this.amountDue,
      notes: notes ?? this.notes,
      issuedAt: issuedAt ?? this.issuedAt,
    );
  }

  DocumentType get documentTypeEnum => DocumentType.fromString(documentType);
  DocumentStatus get documentStatusEnum =>
      DocumentStatus.fromString(documentStatus);

  bool get isDraft => documentStatus == 'DRAFT';
  bool get isValidated => documentStatus == 'VALIDATED';
  bool get isPaid => documentStatus == 'PAID';
  bool get isCancelled => documentStatus == 'CANCELLED';
  bool get isInvoice => documentType == 'INVOICE';
  bool get isQuote => documentType == 'QUOTE';

  @override
  List<Object?> get props => [
    id,
    number,
    documentType,
    documentStatus,
    source,
    cancelReason,
    cancelledAt,
    client,
    animal,
    items,
    payments,
    subtotal,
    taxTotal,
    totalAmount,
    amountPaid,
    amountDue,
    notes,
    issuedAt,
  ];
}

/// Répartition du CA par source.
class RevenueBySourceModel extends Equatable {
  final double manual;
  final double medicalAct;
  final double prescription;
  final double pharmacySale;

  const RevenueBySourceModel({
    this.manual = 0.0,
    this.medicalAct = 0.0,
    this.prescription = 0.0,
    this.pharmacySale = 0.0,
  });

  factory RevenueBySourceModel.fromJson(Map<String, dynamic> json) {
    return RevenueBySourceModel(
      manual: (json['MANUAL'] as num?)?.toDouble() ?? 0.0,
      medicalAct: (json['MEDICAL_ACT'] as num?)?.toDouble() ?? 0.0,
      prescription: (json['PRESCRIPTION'] as num?)?.toDouble() ?? 0.0,
      pharmacySale: (json['PHARMACY_SALE'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  List<Object?> get props => [manual, medicalAct, prescription, pharmacySale];
}

/// Période du dashboard.
class DashboardPeriodModel extends Equatable {
  final String from;
  final String to;

  const DashboardPeriodModel({required this.from, required this.to});

  factory DashboardPeriodModel.fromJson(Map<String, dynamic> json) {
    return DashboardPeriodModel(
      from: json['from'] as String,
      to: json['to'] as String,
    );
  }

  @override
  List<Object?> get props => [from, to];
}

/// Statistiques du dashboard comptabilité.
class AccountingStatsModel extends Equatable {
  final double revenue;
  final double expenses;
  final double netBalance;
  final RevenueBySourceModel revenueBySource;
  final double pendingInvoicesAmount;
  final int unpaidInvoicesCount;
  final int pendingQuotesCount;

  const AccountingStatsModel({
    required this.revenue,
    required this.expenses,
    required this.netBalance,
    required this.revenueBySource,
    required this.pendingInvoicesAmount,
    required this.unpaidInvoicesCount,
    required this.pendingQuotesCount,
  });

  factory AccountingStatsModel.fromJson(Map<String, dynamic> json) {
    return AccountingStatsModel(
      revenue: (json['revenue'] as num?)?.toDouble() ?? 0.0,
      expenses: (json['expenses'] as num?)?.toDouble() ?? 0.0,
      netBalance: (json['net_balance'] as num?)?.toDouble() ?? 0.0,
      revenueBySource: json['revenue_by_source'] != null
          ? RevenueBySourceModel.fromJson(
        json['revenue_by_source'] as Map<String, dynamic>,
      )
          : const RevenueBySourceModel(),
      pendingInvoicesAmount:
      (json['pending_invoices_amount'] as num?)?.toDouble() ?? 0.0,
      unpaidInvoicesCount: json['unpaid_invoices_count'] as int? ?? 0,
      pendingQuotesCount: json['pending_quotes_count'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props => [
    revenue,
    expenses,
    netBalance,
    revenueBySource,
    pendingInvoicesAmount,
    unpaidInvoicesCount,
    pendingQuotesCount,
  ];
}

/// Dashboard comptabilité (BFF).
class AccountingDashboardModel extends Equatable {
  final DashboardPeriodModel period;
  final AccountingStatsModel stats;
  final List<AccountingDocumentSummaryModel> recentDocuments;

  const AccountingDashboardModel({
    required this.period,
    required this.stats,
    required this.recentDocuments,
  });

  factory AccountingDashboardModel.fromJson(Map<String, dynamic> json) {
    return AccountingDashboardModel(
      period: DashboardPeriodModel.fromJson(
        json['period'] as Map<String, dynamic>,
      ),
      stats: AccountingStatsModel.fromJson(
        json['stats'] as Map<String, dynamic>,
      ),
      recentDocuments: (json['recent_documents'] as List<dynamic>)
          .map(
            (e) => AccountingDocumentSummaryModel.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList(),
    );
  }

  @override
  List<Object?> get props => [period, stats, recentDocuments];
}

/// Dépense de clinique.
class ClinicExpenseModel extends Equatable {
  final String id;
  final double amount;
  final double amountPaid;
  final double amountRemaining;
  final String category;
  final String? customCategory;
  final String description;
  final String expenseDate;
  final String status;
  final String? supplierName;
  final String? invoiceNumber;
  final String? paymentMethod;
  final String? notes;
  final UserSummaryModel? creator;
  final DateTime createdAt;

  const ClinicExpenseModel({
    required this.id,
    required this.amount,
    required this.amountPaid,
    required this.amountRemaining,
    required this.category,
    this.customCategory,
    required this.description,
    required this.expenseDate,
    required this.status,
    this.supplierName,
    this.invoiceNumber,
    this.paymentMethod,
    this.notes,
    this.creator,
    required this.createdAt,
  });

  factory ClinicExpenseModel.fromJson(Map<String, dynamic> json) {
    return ClinicExpenseModel(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      amountPaid: (json['amount_paid'] as num?)?.toDouble() ?? 0.0,
      amountRemaining: (json['amount_remaining'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] as String,
      customCategory: json['custom_category'] as String?,
      description: json['description'] as String,
      expenseDate: json['expense_date'] as String,
      status: json['status'] as String,
      supplierName: json['supplier_name'] as String?,
      invoiceNumber: json['invoice_number'] as String?,
      paymentMethod: json['payment_method'] as String?,
      notes: json['notes'] as String?,
      creator: json['creator'] != null
          ? UserSummaryModel.fromJson(json['creator'] as Map<String, dynamic>)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'amount_paid': amountPaid,
      'amount_remaining': amountRemaining,
      'category': category,
      if (customCategory != null) 'custom_category': customCategory,
      'description': description,
      'expense_date': expenseDate,
      'status': status,
      if (supplierName != null) 'supplier_name': supplierName,
      if (invoiceNumber != null) 'invoice_number': invoiceNumber,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (notes != null) 'notes': notes,
      if (creator != null) 'creator': creator!.toJson(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  ExpenseStatus get expenseStatusEnum => ExpenseStatus.fromString(status);
  ExpenseCategory get expenseCategoryEnum =>
      ExpenseCategory.fromString(category);

  @override
  List<Object?> get props => [
    id,
    amount,
    amountPaid,
    amountRemaining,
    category,
    customCategory,
    description,
    expenseDate,
    status,
    supplierName,
    invoiceNumber,
    paymentMethod,
    notes,
    creator,
    createdAt,
  ];
}

// =============================================================================
// Form Data
// =============================================================================

/// Données pour créer/modifier un document comptable.
class AccountingDocumentFormData extends Equatable {
  final String documentType;
  final String? clientId;
  final String? animalId;
  final String? notes;
  final List<AccountingDocumentItemFormData> items;

  const AccountingDocumentFormData({
    required this.documentType,
    this.clientId,
    this.animalId,
    this.notes,
    required this.items,
  });

  Map<String, dynamic> toJson() {
    return {
      'document_type': documentType,
      if (clientId != null) 'client_id': clientId,
      if (animalId != null) 'animal_id': animalId,
      if (notes != null) 'notes': notes,
      'items': items.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [documentType, clientId, animalId, notes, items];
}

/// Données pour une ligne de document.
class AccountingDocumentItemFormData extends Equatable {
  final String description;
  final double quantity;
  final double unitPrice;
  final double taxRate;
  final String? inventoryItemId;

  const AccountingDocumentItemFormData({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    this.taxRate = 0.0,
    this.inventoryItemId,
  });

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'quantity': quantity,
      'unit_price': unitPrice,
      'tax_rate': taxRate,
      if (inventoryItemId != null) 'inventory_item_id': inventoryItemId,
    };
  }

  @override
  List<Object?> get props =>
      [description, quantity, unitPrice, taxRate, inventoryItemId];
}

/// Données pour enregistrer un paiement.
class PaymentFormData extends Equatable {
  final double amount;
  final String paymentMethod;
  final String? reference;
  final String? notes;

  const PaymentFormData({
    required this.amount,
    required this.paymentMethod,
    this.reference,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'payment_method': paymentMethod,
      if (reference != null) 'reference': reference,
      if (notes != null) 'notes': notes,
    };
  }

  @override
  List<Object?> get props => [amount, paymentMethod, reference, notes];
}

/// Données pour créer une dépense.
class ClinicExpenseFormData extends Equatable {
  final double amount;
  final String status;
  final double? amountPaid;
  final String category;
  final String? customCategory;
  final String description;
  final String expenseDate;
  final String? supplierName;
  final String? invoiceNumber;
  final String? paymentMethod;
  final String? notes;

  const ClinicExpenseFormData({
    required this.amount,
    required this.status,
    this.amountPaid,
    required this.category,
    this.customCategory,
    required this.description,
    required this.expenseDate,
    this.supplierName,
    this.invoiceNumber,
    this.paymentMethod,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'status': status,
      if (amountPaid != null) 'amount_paid': amountPaid,
      'category': category,
      if (customCategory != null) 'custom_category': customCategory,
      'description': description,
      'expense_date': expenseDate,
      if (supplierName != null) 'supplier_name': supplierName,
      if (invoiceNumber != null) 'invoice_number': invoiceNumber,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (notes != null) 'notes': notes,
    };
  }

  @override
  List<Object?> get props => [
    amount,
    status,
    amountPaid,
    category,
    customCategory,
    description,
    expenseDate,
    supplierName,
    invoiceNumber,
    paymentMethod,
    notes,
  ];
}