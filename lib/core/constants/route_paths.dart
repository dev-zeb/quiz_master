abstract final class AppRoutes {
  static const String home = '/';
  static const String legacyHome = '/legacy-home';

  static const String settings = '/settings';
  static const String profile = '/profile';

  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String forgotPassword = '/forgot-password';
  static const String verifyEmail = '/verify-email';

  static const String quizzes = '/quizzes';
  static const String quizHistory = '/history';
  static const String quizHistoryDetail = '/history/detail';
  static const String quizGenerate = '/generate';
  static const String quizEditor = '/editor';
  static const String quizPlay = '/play';
  static const String quizResult = '/result';

  static const String topics = '/topics';

  static String topic(String topicId) {
    return '$topics/${Uri.encodeComponent(topicId)}';
  }

  static String chapter({required String topicId, required String chapterId}) {
    return '${topic(topicId)}/chapters/${Uri.encodeComponent(chapterId)}';
  }

  static String signInWithRedirect(String destination) {
    final safeDestination = _normaliseInternalDestination(destination);

    return Uri(
      path: signIn,
      queryParameters: <String, String>{'redirect': safeDestination},
    ).toString();
  }

  static String? redirectDestination(Uri uri) {
    final value = uri.queryParameters['redirect'];

    if (value == null || value.trim().isEmpty) {
      return null;
    }

    return _normaliseInternalDestination(value);
  }

  static String _normaliseInternalDestination(String destination) {
    final trimmed = destination.trim();

    if (!trimmed.startsWith('/') || trimmed.startsWith('//')) {
      return home;
    }

    return trimmed;
  }

  const AppRoutes._();
}
