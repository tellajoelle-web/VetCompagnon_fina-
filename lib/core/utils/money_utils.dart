/// Utilitaires de formatage monétaire pour l'application VetCompagnon.
///
/// La devise principale est le FCFA (Franc CFA).
/// Centralise tous les formats monétaires pour cohérence.
library;

import 'package:intl/intl.dart';

/// Helper de formatage monétaire.
class AppMoneyUtils {
  AppMoneyUtils._();

  // =========================================================================
  // Formats
  // =========================================================================

  /// Formatteur FCFA sans décimales : "15 000 FCFA"
  static final NumberFormat fcfa = NumberFormat('#,##0', 'fr_FR');

  /// Formatteur FCFA avec 2 décimales : "15 000,50 FCFA"
  static final NumberFormat fcfaDecimal = NumberFormat('#,##0.00', 'fr_FR');

  /// Symbole de la devise.
  static const String currency = 'FCFA';

  // =========================================================================
  // Méthodes de formatage
  // =========================================================================

  /// Formate un montant en FCFA (sans décimales).
  /// Exemple : 15000 → "15 000 FCFA"
  static String format(double amount) {
    return '${fcfa.format(amount)} $currency';
  }

  /// Formate un montant en FCFA avec décimales.
  /// Exemple : 15000.50 → "15 000,50 FCFA"
  static String formatDecimal(double amount) {
    return '${fcfaDecimal.format(amount)} $currency';
  }

  /// Formate un montant compact pour affichage dans des cartes :
  /// Exemple : 1500000 → "1,5M FCFA"
  static String formatCompact(double amount) {
    if (amount >= 1000000) {
      final millions = amount / 1000000;
      return '${millions.toStringAsFixed(1)}M $currency';
    }
    if (amount >= 1000) {
      final thousands = amount / 1000;
      return '${thousands.toStringAsFixed(1)}K $currency';
    }
    return format(amount);
  }

  /// Formate un montant court (sans devise) :
  /// Exemple : 15000 → "15 000"
  static String formatShort(double amount) {
    return fcfa.format(amount);
  }

  /// Formate un montant avec signe (+/-) :
  /// Exemple : 15000 → "+15 000 FCFA"
  /// Exemple : -5000 → "-5 000 FCFA"
  static String formatWithSign(double amount) {
    final sign = amount >= 0 ? '+' : '-';
    return '$sign${fcfa.format(amount.abs())} $currency';
  }

  /// Formate un montant pour les dépenses (toujours négatif visuellement) :
  /// Exemple : 15000 → "-15 000 FCFA"
  static String formatExpense(double amount) {
    return '-${fcfa.format(amount.abs())} $currency';
  }

  /// Formate un montant pour les revenus (toujours positif visuellement) :
  /// Exemple : 15000 → "+15 000 FCFA"
  static String formatRevenue(double amount) {
    return '+${fcfa.format(amount.abs())} $currency';
  }

  /// Formate un pourcentage :
  /// Exemple : 20.0 → "20%"
  static String formatPercent(double percent) {
    return '${percent.toStringAsFixed(0)}%';
  }

  /// Formate un taux de TVA :
  /// Exemple : 20.0 → "TVA 20%"
  static String formatTaxRate(double rate) {
    return 'TVA ${rate.toStringAsFixed(0)}%';
  }

  // =========================================================================
  // Calculs
  // =========================================================================

  /// Calcule le montant TTC à partir du HT et du taux de TVA.
  static double calculateTTC(double ht, double taxRatePercent) {
    return ht * (1 + taxRatePercent / 100);
  }

  /// Calcule le montant HT à partir du TTC et du taux de TVA.
  static double calculateHT(double ttc, double taxRatePercent) {
    return ttc / (1 + taxRatePercent / 100);
  }

  /// Calcule le montant de TVA.
  static double calculateTax(double ht, double taxRatePercent) {
    return ht * taxRatePercent / 100;
  }

  /// Calcule le montant restant dû.
  static double calculateRemainingDue(double total, double paid) {
    return (total - paid).clamp(0, double.infinity);
  }

  /// Vérifie si un montant est entièrement payé.
  static bool isFullyPaid(double total, double paid) {
    return paid >= total;
  }
}