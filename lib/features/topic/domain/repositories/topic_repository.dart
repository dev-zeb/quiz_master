import 'package:quiz_master/features/topic/domain/entities/topic.dart';
import 'package:quiz_master/features/topic/domain/entities/chapter.dart';

abstract class TopicRepository {
  List<Topic> getTopics();

  Topic? getTopicById(String id);

  Future<void> updateChapterStatus({
    required String topicId,
    required String chapterId,
    required ChapterStatus status,
  });
}
