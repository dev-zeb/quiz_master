abstract class AppException implements Exception {
  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  const AppException({required this.message, this.cause, this.stackTrace});

  @override
  String toString() {
    return '$runtimeType(message: $message, cause: $cause)';
  }
}

final class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.cause,
    super.stackTrace,
  });
}

final class RequestTimeoutException extends AppException {
  const RequestTimeoutException({
    required super.message,
    super.cause,
    super.stackTrace,
  });
}

final class ServerException extends AppException {
  final int? statusCode;

  const ServerException({
    required super.message,
    this.statusCode,
    super.cause,
    super.stackTrace,
  });
}

final class UnauthorisedException extends AppException {
  const UnauthorisedException({
    required super.message,
    super.cause,
    super.stackTrace,
  });
}

final class ForbiddenException extends AppException {
  const ForbiddenException({
    required super.message,
    super.cause,
    super.stackTrace,
  });
}

final class NotFoundException extends AppException {
  const NotFoundException({
    required super.message,
    super.cause,
    super.stackTrace,
  });
}

final class ParsingException extends AppException {
  const ParsingException({
    required super.message,
    super.cause,
    super.stackTrace,
  });
}

final class LocalStorageException extends AppException {
  const LocalStorageException({
    required super.message,
    super.cause,
    super.stackTrace,
  });
}

final class ValidationException extends AppException {
  final Map<String, String> fieldErrors;

  const ValidationException({
    required super.message,
    this.fieldErrors = const <String, String>{},
    super.cause,
    super.stackTrace,
  });
}

final class AuthenticationException extends AppException {
  const AuthenticationException({
    required super.message,
    super.cause,
    super.stackTrace,
  });
}
