import 'package:quiz_master/core/constants/app_ui_strings.dart';
import 'package:quiz_master/core/constants/storage_keys.dart';

abstract final class AppStrings {
  static const String appName = AppUiStrings.appName;

  // Screen titles
  static const String homePageTitle = 'Home';
  static const String quizzesPageTitle = 'Quizzes';
  static const String addNewQuizPageTitle = 'Add New Quiz';
  static const String updateQuizPageTitle = 'Update Quiz';
  static const String settingsPageTitle = 'Settings';
  static const String profilePageTitle = 'Profile';
  static const String quizResultPageTitle = 'Quiz Result';
  static const String topicsPageTitle = 'Topics';
  static const String recentActivityPageTitle = 'Recent Activity';

  // Quiz fields and actions
  static const String quizTitle = 'Quiz Title';
  static const String question = 'Question';
  static const String questions = 'Questions';
  static const String options = 'Options';
  static const String addOption = 'Add Option';
  static const String option = 'Option';
  static const String saveQuiz = 'Save Quiz';
  static const String updateQuiz = 'Update Quiz';
  static const String startQuiz = 'Start Quiz';

  // Validation messages
  static const String pleaseEnterQuizTitle = 'Please enter a quiz title.';

  static const String pleaseEnterValidTimeDuration =
      'Please enter a valid time duration.';

  static const String pleaseAddAtLeastOneQuestion =
      'Please add at least one question.';

  static const String pleaseEnterQuestionAndOptions =
      'Please complete all questions and options.';

  static const String optionsMustBeUnique = 'Each option must be unique.';

  static const String quizCouldNotBeUpdated = 'The quiz could not be updated.';

  // Success messages
  static const String successfullySavedQuiz =
      'The quiz was saved successfully.';

  static const String successfullyUpdatedQuiz =
      'The quiz was updated successfully.';

  // Empty states
  static const String quizList = 'Quiz List';
  static const String noQuizzes = 'No quizzes available.';

  // Temporary compatibility aliases.
  // New storage code must import StorageKeys directly.

  @Deprecated('Use StorageKeys.quizBoxName.')
  static const String quizBoxName = StorageKeys.quizBoxName;

  @Deprecated('Use StorageKeys.quizHistoryBoxName.')
  static const String quizHistoryBoxName = StorageKeys.quizHistoryBoxName;

  @Deprecated('Use StorageKeys.themeBoxName.')
  static const String themeBoxName = StorageKeys.themeBoxName;

  @Deprecated('Use StorageKeys.chapterStatusBoxName.')
  static const String chapterStatusBoxName = StorageKeys.chapterStatusBoxName;

  const AppStrings._();
}
