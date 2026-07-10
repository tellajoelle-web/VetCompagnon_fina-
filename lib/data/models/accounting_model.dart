import 'package:flutter/material.dart';

import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/utils/money_utils.dart';

class AccountingDocument {
  final String id;
  final String number;
  final String documentType; // INVOICE, QUOTE
  final String documentStatus; // DRAFT, VALIDATED, PAID, CANCELLED
  final String? source;
  final double totalAmount;
  final double amountPaid;
  final double? subtotal;
  final double? taxTotal;
  final String? notes;
  final String? cancelReason;
  final String? issuedAt;
  final DocClient? client;
  final DocAnimal? animal;

  const AccountingDocument({
    required this.id,
    required this.number,
    required this.documentType,
    required this.documentStatus,
    this.source,
    required this.totalAmount,
    required this.amountPaid,
    this.subtotal,
    this.taxTotal,
    this.notes,
    this.cancelReason,
    this.issuedAt,
    this.client,
    this.animal,
  });

  factory AccountingDocument.fromJson(Map<String, dynamic> json) {
    return AccountingDocument(
      id: json['id'] ?? '',
      number: json['number'] ?? '',
      documentType: json['document_type'] ?? 'INVOICE',
      documentStatus: json['document_status'] ?? 'DRAFT',
      source: json['source'],
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0,
      amountPaid: (json['amount_paid'] as num?)?.toDouble() ?? 0,
      subtotal: (json['subtotal'] as num?)?.toDouble(),
      taxTotal: (json['tax_total'] as num?)?.toDouble(),
      notes: json['notes'],
      cancelReason: json['cancel_reason'],
      issuedAt: json['issued_at'],
      client: json['client'] != null ? DocClient.fromJson(json['client']) : null,
      animal: json['animal'] != null ? DocAnimal.fromJson(json['animal']) : null,
    );
  }

  bool get isInvoice => documentType == 'INVOICE';
  String get typeLabel => isInvoice ? 'Facture' : 'Devis';
  String get statusLabel {
    switch (documentStatus) {
      case 'DRAFT': return 'Brouillon';
      case 'VALIDATED': return 'Validé';
      case 'PAID': return 'Payé';
      case 'CANCELLED': return 'Annulé';
      default: return documentStatus;
    }
  }
  Color get statusColor {
    switch (documentStatus) {
      case 'PAID': return AppColors.statusActive;
      case 'VALIDATED': return AppColors.statusCompleted;
      case 'DRAFT': return AppColors.statusPending;
      case 'CANCELLED': return AppColors.statusCanceled;
      default: return Colors.grey;
    }
  }
  double get amountDue => totalAmount - amountPaid;
  String get formattedTotal => MoneyUtils.formatMoney(totalAmount);
}

class DocClient {
  final String id;
  final String name;
  final String? phone;
  final String? photoUrl;

  const DocClient({required this.id, required this.name, this.phone, this.photoUrl});

  factory DocClient.fromJson(Map<String, dynamic> json) {
    return DocClient(
      id: json['id'] ?? '',
      name: json['name'] ?? json['full_name'] ?? '',
      phone: json['phone'],
      photoUrl: json['photo_url'],
    );
  }
}

class DocAnimal {
  final String id;
  final String name;
  final String? photoUrl;

  const DocAnimal({required this.id, required this.name, this.photoUrl});

  factory DocAnimal.fromJson(Map<String, dynamic> json) {
    return DocAnimal(id: json['id'] ?? '', name: json['name'] ?? '', photoUrl: json['photo_url']);
  }
}

class ClinicExpense {
  final String id;
  final double amount;
  final double? amountPaid;
  final double? amountRemaining;
  final String category;
  final String? customCategory;
  final String? description;
  final String? expenseDate;
  final String status; // PAID, PENDING, PARTIAL, OVERDUE
  final String? supplierName;
  final String? invoiceNumber;
  final String? paymentMethod;

  const ClinicExpense({
    required this.id,
    required this.amount,
    this.amountPaid,
    this.amountRemaining,
    required this.category,
    this.customCategory,
    this.description,
    this.expenseDate,
    required this.status,
    this.supplierName,
    this.invoiceNumber,
    this.paymentMethod,
  });

  factory ClinicExpense.fromJson(Map<String, dynamic> json) {
    return ClinicExpense(
      id: json['id'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      amountPaid: (json['amount_paid'] as num?)?.toDouble(),
      amountRemaining: (json['amount_remaining'] as num?)?.toDouble(),
      category: json['category'] ?? 'OTHER',
      customCategory: json['custom_category'],
      description: json['description'],
      expenseDate: json['expense_date'],
      status: json['status'] ?? 'PENDING',
      supplierName: json['supplier_name'],
      invoiceNumber: json['invoice_number'],
      paymentMethod: json['payment_method'],
    );
  }

  String get categoryLabel {
    switch (category) {
      case 'TRANSPORT': return 'Transport';
      case 'SUPPLIES': return 'Fournitures';
      case 'EQUIPMENT': return 'Équipement';
      case 'PERSONNEL': return 'Personnel';
      case 'MEDICATIONS': return 'Médicaments';
      case 'MAINTENANCE': return 'Maintenance';
      case 'TRAINING': return 'Formation';
      default: return customCategory ?? 'Autre';
    }
  }

  String get statusLabel {
    switch (status) {
      case 'PAID': return 'Payée';
      case 'PENDING': return 'En attente';
      case 'PARTIAL': return 'Partielle';
      case 'OVERDUE': return 'En retard';
      default: return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'PAID': return AppColors.statusActive;
      case 'PENDING': return AppColors.statusPending;
      case 'PARTIAL': return AppColors.statusCompleted;
      case 'OVERDUE': return AppColors.statusUrgent;
      default: return Colors.grey;
    }
  }
}
