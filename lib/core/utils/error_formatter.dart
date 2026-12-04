import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:suken_beje/core/network/api_client.dart';
import 'package:suken_beje/features/authentication/data/datasources/firebase_auth_datasource.dart';
import 'package:suken_beje/features/sales/data/datasources/firestore_sales_datasource.dart';

/// Converts technical exceptions into clean, user-friendly messages so raw
/// stack traces, `PlatformException` details, or Firebase codes never appear
/// in the UI.
abstract final class ErrorFormatter {
  static String friendlyMessage(Object error) {
    if (error is ApiException) {
      return error.message;
    }
    if (error is AuthDataException) {
      return error.message;
    }
    if (error is InsufficientStockException) {
      return error.toString();
    }
    if (error is SocketException) {
      return 'No internet connection. Please check your network and try again.';
    }
    if (error is FirebaseAuthException) {
      return _mapFirebaseAuthCode(error.code);
    }
    if (error is FirebaseException) {
      return _mapFirebaseCode(error.code);
    }
    if (error is PlatformException) {
      return _mapPlatformException(error);
    }
    if (error is StateError) {
      final msg = error.message.trim();
      if (msg.isNotEmpty && !msg.contains('Bad state')) {
        return msg;
      }
      return 'Unable to complete this action right now. Please try again.';
    }

    final raw = error.toString();
    final lower = raw.toLowerCase();

    if (lower.contains('user-not-found') ||
        lower.contains('account is not registered')) {
      return 'Your account is not registered. Please contact support.';
    }
    if (lower.contains('network') ||
        lower.contains('unavailable') ||
        lower.contains('socketexception')) {
      return 'No internet connection. Please check your network and try again.';
    }
    if (lower.contains('permission-denied')) {
      return 'You do not have permission to perform this action.';
    }
    if (lower.contains('platformexception') ||
        lower.contains('firebase') ||
        lower.contains('exception:')) {
      return 'Something went wrong. Please try again or contact support.';
    }

    return raw.isEmpty
        ? 'Something went wrong. Please try again or contact support.'
        : raw;
  }

  static String _mapPlatformException(PlatformException e) {
    final code = e.code.toLowerCase();
    final details = (e.message ?? '').toLowerCase();

    if (code.contains('network') || details.contains('network')) {
      return 'No internet connection. Please check your network and try again.';
    }
    if (code == 'sign_in_canceled' || code == 'canceled') {
      return 'Sign-in was cancelled.';
    }
    if (code == 'sign_in_failed' || details.contains('apiexception: 10')) {
      return 'Google sign-in could not be completed. Please try again or sign in with your phone number.';
    }
    return 'Something went wrong. Please try again or contact support.';
  }

  static String _mapFirebaseAuthCode(String code) {
    switch (code) {
      case 'user-not-found':
      case 'user-disabled':
        return 'Your account is not registered. Please contact support.';
      case 'invalid-phone-number':
        return 'The phone number format is invalid.';
      case 'invalid-verification-code':
        return 'Incorrect verification code. Please check the SMS and try again.';
      case 'session-expired':
        return 'The verification code has expired. Please request a new one.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a few minutes and try again.';
      case 'credential-already-in-use':
        return 'This phone number or Google account is already linked to another user.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with this email. Sign in with your phone number and link Google in More.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network and try again.';
      case 'requires-recent-login':
        return 'For your security, please sign out and sign in again before making this change.';
      default:
        return 'Authentication failed. Please try again or contact support.';
    }
  }

  static String _mapFirebaseCode(String code) {
    switch (code) {
      case 'permission-denied':
        return 'You do not have permission to perform this action.';
      case 'unavailable':
      case 'deadline-exceeded':
        return 'No internet connection. Please check your network and try again.';
      case 'not-found':
        return 'The requested record could not be found.';
      default:
        return 'Something went wrong. Please try again or contact support.';
    }
  }
}
