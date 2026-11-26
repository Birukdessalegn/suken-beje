import 'package:suken_beje/core/constants/app_constants.dart';

/// Utilities for validating and normalizing Ethiopian phone numbers (+251).
abstract final class EthiopianPhoneUtils {
  static final RegExp _ethiopianLocalRegex = RegExp(r'^(9|7)\d{8}$');

  /// Normalizes user input (e.g. `0911234567`, `911234567`, `+251911234567`)
  /// into E.164 format (`+251911234567`).
  ///
  /// Returns `null` if the input is not a valid Ethiopian mobile number.
  static String? normalize(String input) {
    final digitsOnly = input.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    String localPart;

    if (digitsOnly.startsWith('+251')) {
      localPart = digitsOnly.substring(4);
    } else if (digitsOnly.startsWith('251')) {
      localPart = digitsOnly.substring(3);
    } else if (digitsOnly.startsWith('0')) {
      localPart = digitsOnly.substring(1);
    } else {
      localPart = digitsOnly;
    }

    if (!_ethiopianLocalRegex.hasMatch(localPart)) {
      return null;
    }

    return '${AppConstants.ethiopiaCountryCode}$localPart';
  }

  /// Returns `true` if [input] is a valid Ethiopian mobile number.
  static bool isValid(String input) => normalize(input) != null;
}
