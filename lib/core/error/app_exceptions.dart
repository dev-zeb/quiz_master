class AppException implements Exception {
  const AppException(this.userMessage, {this.debugMessage});

  final String userMessage;
  final String? debugMessage;

  @override
  String toString() => debugMessage ?? userMessage;
}

class NetworkException extends AppException {
  const NetworkException(super.userMessage, {super.debugMessage});
}

class BackendException extends AppException {
  const BackendException(
    super.userMessage, {
    this.statusCode,
    super.debugMessage,
  });

  final int? statusCode;
}
