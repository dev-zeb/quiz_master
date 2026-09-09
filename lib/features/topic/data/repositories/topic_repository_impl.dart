import 'package:quiz_master/features/topic/data/datasources/topic_definition_data_source.dart';
import 'package:quiz_master/features/topic/data/datasources/topic_progress_local_data_source.dart';
import 'package:quiz_master/features/topic/data/models/chapter_status_model.dart';
import 'package:quiz_master/features/topic/domain/entities/topic.dart';
import 'package:quiz_master/features/topic/domain/entities/chapter.dart';
import 'package:quiz_master/features/topic/domain/repositories/topic_repository.dart';

class TopicRepositoryImpl implements TopicRepository {
  final TopicDefinitionDataSource definitionDataSource;
  final TopicProgressLocalDataSource progressLocalDataSource;

  TopicRepositoryImpl({
    required this.definitionDataSource,
    required this.progressLocalDataSource,
  });

  @override
  List<Topic> getTopics() {
    return definitionDataSource
        .getTopics()
        .map(
          (topic) => topic.toEntity(chapterStatuses: _getStatusMap(topic.id)),
        )
        .toList(growable: false);
  }

  @override
  Topic? getTopicById(String id) {
    final topic = definitionDataSource.getTopicById(id);
    return topic?.toEntity(chapterStatuses: _getStatusMap(id));
  }

  @override
  Future<void> updateChapterStatus({
    required String topicId,
    required String chapterId,
    required ChapterStatus status,
  }) async {
    await progressLocalDataSource.saveTopicStatus(
      ChapterStatusModel.fromEntity(
        topicId: topicId,
        chapterId: chapterId,
        status: status,
      ),
    );
  }

  Map<String, ChapterStatus> _getStatusMap(String topicId) {
    return {
      for (final status in progressLocalDataSource.getChapterStatuses(topicId))
        status.chapterId: status.statusEntity,
    };
  }
}
