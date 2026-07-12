/// Utilitaires de formatage de dates pour l'application VetCompagnon.
///
/// Centralise tous les formats de date utilisés dans l'application
/// pour garantir la cohérence de l'affichage.
library;

import 'package:intl/intl.dart';

/// Helper de formatage de dates.
class AppDateUtils {
  AppDateUtils._();

  // =========================================================================
  // Formats standard
  // =========================================================================

  /// Format date complète : "12 juillet 2026"
  static final DateFormat fullDate = DateFormat('d MMMM yyyy', 'fr_FR');

  /// Format date courte : "12/07/2026"
  static final DateFormat shortDate = DateFormat('dd/MM/yyyy');

  /// Format date ISO : "2026-07-12"
  static final DateFormat isoDate = DateFormat('yyyy-MM-dd');

  /// Format heure : "14:30"
  static final DateFormat time = DateFormat('HH:mm');

  /// Format date + heure : "12/07/2026 14:30"
  static final DateFormat dateTime = DateFormat('dd/MM/yyyy HH:mm');

  /// Format date + heure complète : "12 juillet 2026 à 14:30"
  static final DateFormat fullDateTime =
  DateFormat('d MMMM yyyy \'à\' HH:mm', 'fr_FR');

  /// Format relatif : "Aujourd'hui", "Hier", "Il y a 3 jours"
  static final DateFormat relativeDate = DateFormat('d MMM', 'fr_FR');

  // =========================================================================
  // Méthodes de formatage
  // =========================================================================

  /// Formate une date en format court (12/07/2026).
  static String formatShort(DateTime date) => shortDate.format(date);

  /// Formate une date en format complet (12 juillet 2026).
  static String formatFull(DateTime date) => fullDate.format(date);

  /// Formate une heure (14:30).
  static String formatTime(DateTime date) => time.format(date);

  /// Formate une date + heure (12/07/2026 14:30).
  static String formatDateTime(DateTime date) => dateTime.format(date);

  /// Formate une date + heure complète (12 juillet 2026 à 14:30).
  static String formatFullDateTime(DateTime date) => fullDateTime.format(date);

  /// Formate une date en format ISO (2026-07-12).
  static String formatIso(DateTime date) => isoDate.format(date);

  /// Formate une date de manière relative :
  /// - "À l'instant" (< 1 min)
  /// - "Il y a 5 min" (< 1h)
  /// - "Il y a 3h" (< 24h)
  /// - "Hier" (hier)
  /// - "Il y a 3 jours" (< 7 jours)
  /// - "12/07/2026" (sinon)
  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inSeconds < 60) return 'À l\'instant';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours}h';
    if (diff.inDays == 1) return 'Hier';
    if (diff.inDays < 7) return 'Il y a ${diff.inDays} jours';
    if (diff.inDays < 365) return relativeDate.format(date);
    return shortDate.format(date);
  }

  /// Formate une date pour affichage dans un RDV :
  /// - "Aujourd'hui à 14:30"
  /// - "Demain à 09:00"
  /// - "Lundi à 10:00"
  /// - "12/07/2026 à 14:30"
  static String formatAppointmentDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateDay = DateTime(date.year, date.month, date.day);
    final diff = dateDay.difference(today).inDays;
    final timeStr = time.format(date);

    if (diff == 0) return "Aujourd'hui à $timeStr";
    if (diff == 1) return 'Demain à $timeStr';
    if (diff > 1 && diff < 7) {
      final dayName = DateFormat('EEEE', 'fr_FR').format(date);
      final capitalized =
          dayName[0].toUpperCase() + dayName.substring(1);
      return '$capitalized à $timeStr';
    }
    return '${shortDate.format(date)} à $timeStr';
  }

  /// Calcule l'âge à partir d'une date de naissance.
  /// Retourne une chaîne formatée : "5 ans", "3 mois", "15 jours".
  static String calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int years = now.year - birthDate.year;
    int months = now.month - birthDate.month;
    int days = now.day - birthDate.day;

    if (days < 0) {
      months--;
      final prevMonth = DateTime(now.year, now.month, 0);
      days += prevMonth.day;
    }
    if (months < 0) {
      years--;
      months += 12;
    }

    if (years > 0) return '$years an${years > 1 ? 's' : ''}';
    if (months > 0) return '$months mois';
    return '$days jour${days > 1 ? 's' : ''}';
  }

  /// Parse une date ISO 8601 en toute sécurité.
  /// Retourne null si le parsing échoue.
  static DateTime? tryParseIso(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    return DateTime.tryParse(dateStr);
  }

  /// Vérifie si une date est dans le passé.
  static bool isPast(DateTime date) => date.isBefore(DateTime.now());

  /// Vérifie si une date est dans le futur.
  static bool isFuture(DateTime date) => date.isAfter(DateTime.now());

  /// Vérifie si une date est aujourd'hui.
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }
}