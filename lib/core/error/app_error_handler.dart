import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:quiz_master/core/error/app_exception.dart';
import 'package:quiz_master/core/error/app_failure.dart';

abstract final class AppErrorHandler {
  static AppFailure toFailure(Object error, [StackTrace? stackTrace]) {
    if (error is AppFailure) {
      return error;
    }

    if (error is NetworkException || error is SocketException) {
      return NetworkFailure(cause: error, stackTrace: stackTrace);
    }

    if (error is RequestTimeoutException || error is TimeoutException) {
      return TimeoutFailure(cause: error, stackTrace: stackTrace);
    }

    if (error is UnauthorisedException) {
      return UnauthorisedFailure(
        message: error.message,
        cause: error,
        stackTrace: stackTrace ?? error.stackTrace,
      );
    }

    if (error is ForbiddenException) {
      return ForbiddenFailure(
        message: error.message,
        cause: error,
        stackTrace: stackTrace ?? error.stackTrace,
      );
    }

    if (error is NotFoundException) {
      return NotFoundFailure(
        message: error.message,
        cause: error,
        stackTrace: stackTrace ?? error.stackTrace,
      );
    }

    if (error is ServerException) {
      return ServerFailure(
        message: error.message,
        statusCode: error.statusCode,
        cause: error,
        stackTrace: stackTrace ?? error.stackTrace,
      );
    }

    if (error is ParsingException ||
        error is FormatException ||
        error is JsonUnsupportedObjectError) {
      return ParsingFailure(cause: error, stackTrace: stackTrace);
    }

    if (error is LocalStorageException ||
        error is FileSystemException ||
        error is PlatformException) {
      return StorageFailure(
        message: error is LocalStorageException
            ? error.message
            : 'The app could not access locally stored data.',
        cause: error,
        stackTrace: stackTrace,
      );
    }

    if (error is ValidationException) {
      return ValidationFailure(
        message: error.message,
        fieldErrors: error.fieldErrors,
        cause: error,
        stackTrace: stackTrace ?? error.stackTrace,
      );
    }

    if (error is AuthenticationException) {
      return AuthenticationFailure(
        message: error.message,
        cause: error,
        stackTrace: stackTrace ?? error.stackTrace,
      );
    }

    return UnknownFailure(cause: error, stackTrace: stackTrace);
  }

  static void handleFlutterError(FlutterErrorDetails details) {
    FlutterError.presentError(details);

    _log(
      error: details.exception,
      stackTrace: details.stack,
      context: details.context?.toDescription(),
    );
  }

  static bool handlePlatformError(Object error, StackTrace stackTrace) {
    _log(
      error: error,
      stackTrace: stackTrace,
      context: 'Uncaught platform error',
    );

    return true;
  }

  static void handleZoneError(Object error, StackTrace stackTrace) {
    _log(error: error, stackTrace: stackTrace, context: 'Uncaught zone error');
  }

  static void _log({
    required Object error,
    StackTrace? stackTrace,
    String? context,
  }) {
    if (!kDebugMode) {
      // A crash-reporting adapter will be added later.
      return;
    }

    debugPrint('''
━━━━━━━━━━━━━━━━ APP ERROR ━━━━━━━━━━━━━━━━
Context: ${context ?? 'Unknown'}
Error: $error
Stack trace:
${stackTrace ?? StackTrace.current}
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
''');
  }

  const AppErrorHandler._();
}
