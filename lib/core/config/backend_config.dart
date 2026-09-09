import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class BackendConfig {
  static const String _baseUrlKey = 'BASE_URL';

  static Uri get baseUri {
    final rawValue = dotenv.get(_baseUrlKey, fallback: 'http://10.0.2.2:8000');

    final normalised = rawValue.endsWith('/')
        ? rawValue.substring(0, rawValue.length - 1)
        : rawValue;

    final uri = Uri.tryParse(normalised);

    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw const FormatException('BASE_URL must be a valid absolute URL.');
    }

    return uri;
  }

  static String get baseUrl => baseUri.toString();

  static Uri endpoint(String path) {
    final normalisedPath = path.startsWith('/') ? path.substring(1) : path;

    return baseUri.resolve(normalisedPath);
  }

  static Uri get quizFromTextUri {
    return endpoint('/api/v1/quiz/from-text');
  }

  static Uri get quizFromFileUri {
    return endpoint('/api/v1/quiz/from-file');
  }

  // Compatibility getters for current HTTP code.
  static String get quizFromText => quizFromTextUri.toString();

  static String get quizFromFile => quizFromFileUri.toString();

  const BackendConfig._();
}
