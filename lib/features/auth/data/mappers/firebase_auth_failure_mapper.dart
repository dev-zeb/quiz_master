import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:quiz_master/core/error/app_failure.dart';

abstract final class FirebaseAuthFailureMapper {
  static AppFailure map(Object error, [StackTrace? stackTrace]) {
    if (error is GoogleSignInException) {
      final cancelled = error.code == GoogleSignInExceptionCode.canceled;
      return AuthenticationFailure(
        message: cancelled
            ? 'Sign in was cancelled.'
            : 'Google sign in could not be completed.',
        reason: cancelled
            ? AuthenticationFailureType.cancelled
            : AuthenticationFailureType.unknown,
        cause: error,
        stackTrace: stackTrace,
      );
    }
    if (error is! FirebaseAuthException) {
      return UnknownFailure(cause: error, stackTrace: stackTrace);
    }

    final (reason, message) = switch (error.code) {
      'invalid-credential' || 'wrong-password' => (
        AuthenticationFailureType.invalidCredentials,
        'Incorrect email or password. Please try again.',
      ),
      'invalid-email' => (
        AuthenticationFailureType.invalidEmail,
        'Enter a valid email address.',
      ),
      'email-already-in-use' => (
        AuthenticationFailureType.emailAlreadyInUse,
        'An account already exists with this email.',
      ),
      'weak-password' => (
        AuthenticationFailureType.weakPassword,
        'Choose a stronger password and try again.',
      ),
      'user-disabled' => (
        AuthenticationFailureType.userDisabled,
        'This account has been disabled.',
      ),
      'user-not-found' => (
        AuthenticationFailureType.userNotFound,
        'No account was found for this email.',
      ),
      'too-many-requests' => (
        AuthenticationFailureType.tooManyRequests,
        'Too many attempts. Please wait and try again.',
      ),
      'network-request-failed' => (
        AuthenticationFailureType.network,
        'Check your internet connection and try again.',
      ),
      'operation-not-allowed' => (
        AuthenticationFailureType.operationNotAllowed,
        'This sign-in method is not available.',
      ),
      'no-current-user' => (
        AuthenticationFailureType.noCurrentUser,
        'Sign in to continue.',
      ),
      _ => (
        AuthenticationFailureType.unknown,
        'Authentication could not be completed. Please try again.',
      ),
    };
    return AuthenticationFailure(
      message: message,
      reason: reason,
      cause: error,
      stackTrace: stackTrace,
    );
  }

  const FirebaseAuthFailureMapper._();
}
