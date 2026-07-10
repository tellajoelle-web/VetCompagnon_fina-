import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';

class AppDateUtils {
  static String formatDateTime(DateTime d) =>
      DateFormat('dd/MM/yyyy à HH:mm', 'fr_FR').format(d);

  static String formatDate(DateTime d) =>
      DateFormat('dd/MM/yyyy', 'fr_FR').format(d);

  static String formatTime(DateTime d) =>
      DateFormat('HH:mm', 'fr_FR').format(d);

  static String formatRelative(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inDays == 0) {
      if (diff.inHours == 0) return 'Il y a ${diff.inMinutes} min';
      return 'Il y a ${diff.inHours}h';
    }
    if (diff.inDays == 1) return 'Hier';
    if (diff.inDays < 7) return 'Il y a ${diff.inDays}j';
    return formatDate(d);
  }

  static DateTime? parseIsoDate(String s) => DateTime.tryParse(s);

  static int daysBetween(DateTime a, DateTime b) => b.difference(a).inDays;

  static bool isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }
}
