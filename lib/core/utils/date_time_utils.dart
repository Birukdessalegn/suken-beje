import 'package:intl/intl.dart';
import 'package:suken_beje/core/constants/app_constants.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Handles UTC storage and Africa/Addis_Ababa display formatting.
abstract final class DateTimeUtils {
  static bool _initialized = false;

  static void initialize() {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    _initialized = true;
  }

  /// Returns the current UTC timestamp.
  static DateTime nowUtc() => DateTime.now().toUtc();

  /// Converts a UTC [DateTime] to `Africa/Addis_Ababa` local time.
  static tz.TZDateTime toAddisAbaba(DateTime utcDateTime) {
    initialize();
    final location = tz.getLocation(AppConstants.displayTimezone);
    return tz.TZDateTime.from(utcDateTime.toUtc(), location);
  }

  /// Formats a UTC [DateTime] for display in `Africa/Addis_Ababa`.
  static String formatAddisAbaba(
    DateTime utcDateTime, {
    String pattern = 'MMM d, yyyy • h:mm a',
  }) {
    final addisTime = toAddisAbaba(utcDateTime);
    return DateFormat(pattern).format(addisTime);
  }
}
