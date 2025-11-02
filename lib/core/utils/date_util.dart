import 'package:intl/intl.dart';

class DateUtil {
  static const String defaultDateFormat = 'dd MMMM yyyy';
  static const String defaultDateTimeFormat = 'dd MMMM yyyy HH:mm';
  static const String apiDateFormat = 'yyyy-MM-dd';
  static const String apiDateTimeFormat = 'yyyy-MM-ddTHH:mm:ssZ';

  static final DateFormat _indonesianDateFormat = DateFormat(
    defaultDateFormat,
    'id',
  );
  static final DateFormat _indonesianDateTimeFormat = DateFormat(
    defaultDateTimeFormat,
    'id',
  );
  static final DateFormat _apiDateFormat = DateFormat(apiDateFormat);
  static final DateFormat _apiDateTimeFormat = DateFormat(apiDateTimeFormat);

  static String formatDate(DateTime date) {
    return _indonesianDateFormat.format(date);
  }

  static String formatDateTime(DateTime dateTime) {
    return _indonesianDateTimeFormat.format(dateTime);
  }

  static String formatDateForApi(DateTime date) {
    return _apiDateFormat.format(date);
  }

  static String formatDateTimeForApi(DateTime dateTime) {
    return _apiDateTimeFormat.format(dateTime.toUtc());
  }

  static DateTime? parseDateFromApi(String? dateString) {
    if (dateString == null || dateString.isEmpty) return null;
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      return null;
    }
  }

  static String getRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 7) {
      return formatDate(dateTime);
    } else if (difference.inDays > 0) {
      return '${difference.inDays} hari yang lalu';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} jam yang lalu';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} menit yang lalu';
    } else {
      return 'Baru saja';
    }
  }

  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day;
  }

  static DateTime getStartOfWeek(DateTime date) {
    final weekday = date.weekday;
    return date.subtract(Duration(days: weekday - 1));
  }

  static DateTime getEndOfWeek(DateTime date) {
    final weekday = date.weekday;
    return date.add(Duration(days: 7 - weekday));
  }

  static DateTime getStartOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  static DateTime getEndOfMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 0);
  }
}
