import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart' hide ErrorFormatter;
import 'package:suken_beje/core/utils/error_formatter.dart';
import 'package:suken_beje/features/authentication/data/datasources/firebase_auth_datasource.dart';

void main() {
  group('ErrorFormatter', () {
    test('maps user-not-found to friendly registration message', () {
      final msg = ErrorFormatter.friendlyMessage(
        FirebaseAuthException(code: 'user-not-found'),
      );
      expect(
        msg,
        'Your account is not registered. Please contact support.',
      );
    });

    test('maps PlatformException sign_in_failed without raw technical text', () {
      final msg = ErrorFormatter.friendlyMessage(
        PlatformException(
          code: 'sign_in_failed',
          message: 'com.google.android.gms.common.api.ApiException: 10',
        ),
      );
      expect(msg.toLowerCase(), isNot(contains('platformexception')));
      expect(msg.toLowerCase(), isNot(contains('apiexception')));
      expect(msg, contains('Google sign-in'));
    });

    test('maps SocketException and Firebase unavailable to offline message', () {
      expect(
        ErrorFormatter.friendlyMessage(const SocketException('Failed host')),
        'No internet connection. Please check your network and try again.',
      );
      expect(
        ErrorFormatter.friendlyMessage(
          FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
        ),
        'No internet connection. Please check your network and try again.',
      );
    });

    test('hides raw Exception: strings from UI', () {
      final msg = ErrorFormatter.friendlyMessage(
        Exception('PlatformException(sign_in_failed, debug)'),
      );
      expect(msg, 'Something went wrong. Please try again or contact support.');
    });

    test('preserves AuthDataException messages', () {
      const err = AuthDataException('Custom auth message');
      expect(ErrorFormatter.friendlyMessage(err), 'Custom auth message');
    });
  });
}
