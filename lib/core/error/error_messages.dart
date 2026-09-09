abstract final class ErrorMessages {
  static const String unknown = 'Something went wrong. Please try again.';

  static const String networkUnavailable =
      'No internet connection is available.';

  static const String requestTimeout =
      'The request took too long. Please try again.';

  static const String server = 'The server could not complete the request.';

  static const String unauthorised =
      'Your session has expired. Please sign in again.';

  static const String forbidden =
      'You do not have permission to perform this action.';

  static const String notFound =
      'The requested information could not be found.';

  static const String invalidData = 'The received data could not be processed.';

  static const String localStorage =
      'The app could not access locally stored data.';

  static const String validation =
      'Some of the provided information is invalid.';

  const ErrorMessages._();
}
