import 'package:quiz_master/core/error/error_messages.dart';

enum FailureType {
  network,
  timeout,
  server,
  unauthorised,
  forbidden,
  notFound,
  parsing,
  storage,
  validation,
  authentication,
  cancelled,
  unknown,
}

abstract class AppFailure {
  final FailureType type;
  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  const AppFailure({
    required this.type,
    required this.message,
    this.cause,
    this.stackTrace,
  });

  bool get isRecoverable {
    return switch (type) {
      FailureType.network || FailureType.timeout || FailureType.server => true,
      FailureType.unauthorised ||
      FailureType.forbidden ||
      FailureType.notFound ||
      FailureType.parsing ||
      FailureType.storage ||
      FailureType.validation ||
      FailureType.authentication ||
      FailureType.cancelled ||
      FailureType.unknown => false,
    };
  }

  @override
  String toString() {
    return '$runtimeType(type: $type, message: $message)';
  }
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure({
    super.message = ErrorMessages.networkUnavailable,
    super.cause,
    super.stackTrace,
  }) : super(type: FailureType.network);
}

final class TimeoutFailure extends AppFailure {
  const TimeoutFailure({
    super.message = ErrorMessages.requestTimeout,
    super.cause,
    super.stackTrace,
  }) : super(type: FailureType.timeout);
}

final class ServerFailure extends AppFailure {
  final int? statusCode;

  const ServerFailure({
    super.message = ErrorMessages.server,
    this.statusCode,
    super.cause,
    super.stackTrace,
  }) : super(type: FailureType.server);
}

final class UnauthorisedFailure extends AppFailure {
  const UnauthorisedFailure({
    super.message = ErrorMessages.unauthorised,
    super.cause,
    super.stackTrace,
  }) : super(type: FailureType.unauthorised);
}

final class ForbiddenFailure extends AppFailure {
  const ForbiddenFailure({
    super.message = ErrorMessages.forbidden,
    super.cause,
    super.stackTrace,
  }) : super(type: FailureType.forbidden);
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure({
    super.message = ErrorMessages.notFound,
    super.cause,
    super.stackTrace,
  }) : super(type: FailureType.notFound);
}

final class ParsingFailure extends AppFailure {
  const ParsingFailure({
    super.message = ErrorMessages.invalidData,
    super.cause,
    super.stackTrace,
  }) : super(type: FailureType.parsing);
}

final class StorageFailure extends AppFailure {
  const StorageFailure({
    super.message = ErrorMessages.localStorage,
    super.cause,
    super.stackTrace,
  }) : super(type: FailureType.storage);
}

final class ValidationFailure extends AppFailure {
  final Map<String, String> fieldErrors;

  const ValidationFailure({
    super.message = ErrorMessages.validation,
    this.fieldErrors = const <String, String>{},
    super.cause,
    super.stackTrace,
  }) : super(type: FailureType.validation);
}

final class AuthenticationFailure extends AppFailure {
  final AuthenticationFailureType reason;

  const AuthenticationFailure({
    required super.message,
    this.reason = AuthenticationFailureType.unknown,
    super.cause,
    super.stackTrace,
  }) : super(type: FailureType.authentication);
}

enum AuthenticationFailureType {
  invalidCredentials,
  invalidEmail,
  emailAlreadyInUse,
  weakPassword,
  userDisabled,
  userNotFound,
  tooManyRequests,
  network,
  operationNotAllowed,
  cancelled,
  noCurrentUser,
  unknown,
}

final class CancelledFailure extends AppFailure {
  const CancelledFailure({
    super.message = 'The operation was cancelled.',
    super.cause,
    super.stackTrace,
  }) : super(type: FailureType.cancelled);
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure({
    super.message = ErrorMessages.unknown,
    super.cause,
    super.stackTrace,
  }) : super(type: FailureType.unknown);
}
