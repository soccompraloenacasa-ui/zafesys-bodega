import 'package:intl/intl.dart';

class Helpers {
  static String formatDate(DateTime date) {
    final formatter = DateFormat('EEEE, d MMMM', 'es_CO');
    return _capitalizeFirst(formatter.format(date));
  }

  static String formatDateShort(DateTime date) {
    final formatter = DateFormat('d MMM', 'es_CO');
    return formatter.format(date);
  }

  static String formatTime(String? time) {
    if (time == null || time.isEmpty) return '--:--';
    try {
      final parts = time.split(':');
      if (parts.length >= 2) {
        int hour = int.parse(parts[0]);
        int minute = int.parse(parts[1]);
        final period = hour >= 12 ? 'PM' : 'AM';
        if (hour > 12) hour -= 12;
        if (hour == 0) hour = 12;
        return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
      }
    } catch (e) {
      // Return original if parsing fails
    }
    return time;
  }

  static String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static String getDateRangeLabel(DateTime start, DateTime end) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    if (isSameDay(start, today) && isSameDay(end, today)) {
      return 'Hoy';
    } else if (isSameDay(start, tomorrow) && isSameDay(end, tomorrow)) {
      return 'Mañana';
    } else if (isSameDay(start, end)) {
      return formatDateShort(start);
    } else {
      return '${formatDateShort(start)} - ${formatDateShort(end)}';
    }
  }
}
