import 'package:intl/intl.dart';
import 'package:suken_beje/core/constants/app_constants.dart';

/// Formats integer minor units (cents) into Ethiopian Birr (ETB) display strings.
///
/// 100 minor units = 1 ETB.
abstract final class CurrencyFormatter {
  static final NumberFormat _decimalFormat = NumberFormat('#,##0.00', 'en_US');
  static final NumberFormat _wholeFormat = NumberFormat('#,##0', 'en_US');

  /// Converts [minorUnits] to a double ETB value.
  static double toMajorUnits(int minorUnits) {
    return minorUnits / AppConstants.minorUnitsPerEtb;
  }

  /// Converts a major ETB [amount] to integer minor units (cents).
  static int toMinorUnits(double amount) {
    return (amount * AppConstants.minorUnitsPerEtb).round();
  }

  /// Formats [minorUnits] as e.g. `1,250.00 ETB` or `1,250 ETB` if whole.
  static String formatEtb(
    int minorUnits, {
    String currencyLabel = AppConstants.currencyCode,
    bool showDecimalsWhenWhole = false,
  }) {
    final isNegative = minorUnits < 0;
    final absUnits = minorUnits.abs();
    final major = absUnits / AppConstants.minorUnitsPerEtb;
    final formatted = (!showDecimalsWhenWhole && absUnits % 100 == 0)
        ? _wholeFormat.format(major)
        : _decimalFormat.format(major);

    final prefix = isNegative ? '-' : '';
    return '$prefix$formatted $currencyLabel';
  }
}
