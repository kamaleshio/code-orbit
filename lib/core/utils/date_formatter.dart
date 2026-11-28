import 'package:intl/intl.dart';

class DateFormatter {
  const DateFormatter._();

  static final DateFormat _fullDate = DateFormat('MMM d, yyyy');
  static final DateFormat _shortDate = DateFormat('MMM d');
  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd');
  static final DateFormat _time12h = DateFormat('h:mm a');

  static String formatFull(DateTime date) => _fullDate.format(date.toLocal());
  static String formatShort(DateTime date) => _shortDate.format(date.toLocal());
  static String formatIso(DateTime date) => _isoDate.format(date.toLocal());
  static String formatTime(DateTime date) => _time12h.format(date.toLocal());

  static bool isSameDay(DateTime a, DateTime b) {
    final la = a.toLocal();
    final lb = b.toLocal();
    return la.year == lb.year && la.month == lb.month && la.day == lb.day;
  }

  static bool isToday(DateTime date) {
    return isSameDay(date, DateTime.now());
  }

  static bool isYesterday(DateTime date) {
    return isSameDay(date, DateTime.now().subtract(const Duration(days: 1)));
  }

  static String relativeDate(DateTime date) {
    if (isToday(date)) return 'Today';
    if (isYesterday(date)) return 'Yesterday';
    return formatFull(date);
  }
}
