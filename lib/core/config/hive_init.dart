import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:quiz_master/core/constants/storage_keys.dart';
import 'package:quiz_master/features/quiz/data/models/question_model.dart';
import 'package:quiz_master/features/quiz/data/models/quiz_history_model.dart';
import 'package:quiz_master/features/quiz/data/models/quiz_model.dart';
import 'package:quiz_master/features/topic/data/models/chapter_status_model.dart';

Future<void> initializeHive() async {
  final appDocumentDir = await getApplicationDocumentsDirectory();
  Hive.init(appDocumentDir.path);

  _registerAdapterSafe(QuizModelAdapter());
  _registerAdapterSafe(QuestionModelAdapter());
  _registerAdapterSafe(QuizHistoryModelAdapter());
  _registerAdapterSafe(ChapterStatusModelAdapter());

  await Hive.openBox<String>(StorageKeys.themeBoxName);
  await _openOrRecreateBox<QuizModel>(StorageKeys.quizBoxName);
  await _openOrRecreateBox<QuizHistoryModel>(StorageKeys.quizHistoryBoxName);
  await _openOrRecreateBox<ChapterStatusModel>(
    StorageKeys.chapterStatusBoxName,
  );
}

void _registerAdapterSafe<T>(TypeAdapter<T> adapter) {
  if (!Hive.isAdapterRegistered(adapter.typeId)) {
    Hive.registerAdapter(adapter);
  }
}

Future<void> _openOrRecreateBox<T>(String name) async {
  try {
    await Hive.openBox<T>(name);
  } catch (error, stackTrace) {
    debugPrint('[Hive] Failed to open box $name. Recreating it.');
    debugPrint('Error: $error');
    debugPrint('Stack: $stackTrace');
    await Hive.deleteBoxFromDisk(name);
    await Hive.openBox<T>(name);
  }
}
