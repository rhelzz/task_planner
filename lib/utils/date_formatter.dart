import 'package:intl/intl.dart';

class DateFormatter {
  static String formatDueDate(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final dateOnly = DateTime(dueDate.year, dueDate.month, dueDate.day);

    final timeFormat = DateFormat('HH:mm');
    
    if (dateOnly == today) {
      return 'Hari ini, ${timeFormat.format(dueDate)} WIB';
    } else if (dateOnly == tomorrow) {
      return 'Besok, ${timeFormat.format(dueDate)} WIB';
    } else if (dateOnly.isBefore(today)) {
      final difference = today.difference(dateOnly).inDays;
      if (difference == 1) {
        return 'Kemarin, ${timeFormat.format(dueDate)} WIB';
      } else if (difference < 7) {
        return '$difference hari lalu, ${timeFormat.format(dueDate)} WIB';
      }
    }
    
    return '${DateFormat('dd MMM yyyy').format(dueDate)}, ${timeFormat.format(dueDate)} WIB';
  }

  static String formatShortDate(DateTime date) {
    return DateFormat('dd MMM, HH:mm').format(date);
  }

  static bool isOverdue(DateTime dueDate, bool isCompleted) {
    if (isCompleted) return false;
    return dueDate.isBefore(DateTime.now());
  }

  static bool isDueToday(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return dateOnly == today;
  }
}
