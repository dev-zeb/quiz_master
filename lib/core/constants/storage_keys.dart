abstract final class StorageKeys {
  static const String quizBoxName = 'quiz_data';
  static const String quizHistoryBoxName = 'quiz_history';
  static const String themeBoxName = 'theme_data';
  static const String chapterStatusBoxName = 'chapter_status';

  // These will be used in later batches.
  static const String activityBoxName = 'recent_activity';
  static const String appPreferencesBoxName = 'app_preferences';

  // Secure-storage keys for the future JWT session system.
  static const String accessToken = 'auth_access_token';
  static const String refreshToken = 'auth_refresh_token';
  static const String sessionUser = 'auth_session_user';

  const StorageKeys._();
}
