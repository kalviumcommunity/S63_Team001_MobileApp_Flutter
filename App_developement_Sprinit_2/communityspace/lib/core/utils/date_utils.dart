import 'package:intl/intl.dart';

class DateUtilsEx {
  DateUtilsEx._();

  /// Parses "HH:mm" into a [DateTime] for the given [date] (local time).
  static DateTime parseTimeOfDayToDate(String hhmm, DateTime date) {
    final parts = hhmm.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  static String formatDate(DateTime dt) => DateFormat.yMMMd().format(dt);
}

