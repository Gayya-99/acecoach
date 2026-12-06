import 'package:intl/intl.dart';

/// Dates are stored in Firestore as "yyyy-MM-dd" text. This keeps them free
/// of time zones and lets Firestore sort and filter them as plain strings.
class DateUtil {
  DateUtil._();

  static final DateFormat _key = DateFormat('yyyy-MM-dd');
  static final DateFormat _short = DateFormat('d MMM');
  static final DateFormat _long = DateFormat('EEE, d MMM yyyy');

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime today() => dateOnly(DateTime.now());

  static String toKey(DateTime d) => _key.format(d);

  static DateTime fromKey(String key) => _key.parseStrict(key);

  static String short(DateTime d) => _short.format(d);

  static String long(DateTime d) => _long.format(d);

  /// "Today", "Yesterday" or a short date.
  static String friendly(DateTime d) {
    final diff = today().difference(dateOnly(d)).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return long(d);
  }

  /// Monday of the week that contains [d].
  static DateTime weekStart(DateTime d) => dateOnly(d).subtract(Duration(days: d.weekday - 1));
}
