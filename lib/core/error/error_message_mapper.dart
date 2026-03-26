import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import 'app_exceptions.dart';

class AppErrorMapper {
  static String toMessage(
    Object error, {
    String fallbackMessage = 'Something went wrong. Please try again.',
  }) {
    if (error is AppException) return error.userMessage;

    if (error is FirebaseAuthException) {
      return _mapFirebaseAuthError(error);
    }

    if (error is TimeoutException) {
      return 'The request timed out. Please try again.';
    }

    if (error is SocketException || error is http.ClientException) {
      return 'Could not reach the server. Check your connection and try again.';
    }

    if (error is FormatException) {
      return 'The server sent an invalid response. Please try again later.';
    }

    final normalized = error.toString().toLowerCase();
    if (normalized.contains('clientexception') ||
        normalized.contains('socketexception')) {
      return 'Could not reach the server. Check your connection and try again.';
    }
    if (normalized.contains('timeout')) {
      return 'The request timed out. Please try again.';
    }

    return fallbackMessage;
  }

  static String toAuthMessage(Object error, {required bool isSignIn}) {
    if (error is FirebaseAuthException) {
      return _mapFirebaseAuthError(error, isSignIn: isSignIn);
    }

    return toMessage(
      error,
      fallbackMessage:
          'Something went wrong while signing you '
          '${isSignIn ? 'in' : 'up'}. Please try again.',
    );
  }

  static String _mapFirebaseAuthError(
    FirebaseAuthException error, {
    bool isSignIn = true,
  }) {
    switch (error.code) {
      case 'invalid-email':
        return "That email address doesn't look right. Double-check and try again.";
      case 'user-disabled':
        return 'This account has been disabled. Please contact support if this is unexpected.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return isSignIn
            ? 'Incorrect email or password. Please try again.'
            : 'Those credentials are not valid.';
      case 'email-already-in-use':
        return 'An account already exists with this email. Try signing in instead.';
      case 'weak-password':
        return 'That password is too weak. Try something longer with a mix of characters.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection and try again.';
      case 'operation-not-allowed':
        return 'This sign-in method is not available right now.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'ABORTED_BY_USER':
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
        return 'Sign-in was cancelled before it completed.';
      default:
        return error.message ??
            'Something went wrong while signing you '
                '${isSignIn ? 'in' : 'up'}. Please try again.';
    }
  }
}
