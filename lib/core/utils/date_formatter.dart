import 'package:intl/intl.dart';

/// Date formatting helpers. Default display format: `dd MMM yyyy`.
abstract final class DateFormatter {
  static final DateFormat _display = DateFormat('dd MMM yyyy');
  static final DateFormat _short = DateFormat('dd MMM');
  static final DateFormat _displayWithTime = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _time = DateFormat('hh:mm a');
  static final DateFormat _api = DateFormat('yyyy-MM-dd');

  static String format(DateTime date) => _display.format(date);

  /// Day and month only, e.g. `03 Dec` (prototype list rows).
  static String formatShort(DateTime date) => _short.format(date);

  static String formatWithTime(DateTime date) => _displayWithTime.format(date);

  static String formatTime(DateTime date) => _time.format(date);

  static String toApi(DateTime date) => _api.format(date);

  static DateTime? tryParseApi(String value) {
    try {
      return _api.parseStrict(value);
    } on FormatException {
      return null;
    }
  }

  /// Date-only API strings stay on the local calendar day (no UTC shift).
  static DateTime? parseApi(Object? value) {
    if (value is! String || value.isEmpty) return null;
    if (value.length >= 10 && value[4] == '-' && value[7] == '-') {
      final date = tryParseApi(value.substring(0, 10));
      if (value.length == 10) return date;
    }
    return DateTime.tryParse(value)?.toLocal();
  }

  static DateTime parseApiStrict(Object? value) {
    final parsed = parseApi(value);
    if (parsed == null) {
      throw FormatException('Invalid date: $value');
    }
    return parsed;
  }
}
