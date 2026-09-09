import 'package:hive/hive.dart';
import 'package:quiz_master/features/topic/data/models/chapter_status_model.dart';

abstract class TopicProgressLocalDataSource {
  List<ChapterStatusModel> getChapterStatuses(String topicId);

  ChapterStatusModel? getChapterStatus({
    required String topicId,
    required String chapterId,
  });

  Future<void> saveTopicStatus(ChapterStatusModel status);
}

class HiveTopicProgressLocalDataSource implements TopicProgressLocalDataSource {
  final Box<ChapterStatusModel> _statusBox;

  HiveTopicProgressLocalDataSource({required Box<ChapterStatusModel> statusBox})
    : _statusBox = statusBox;

  @override
  List<ChapterStatusModel> getChapterStatuses(String topicId) {
    return _statusBox.values
        .where((status) => status.topicId == topicId)
        .toList(growable: false);
  }

  @override
  ChapterStatusModel? getChapterStatus({
    required String topicId,
    required String chapterId,
  }) {
    return _statusBox.get(
      ChapterStatusModel.keyFor(topicId: topicId, chapterId: chapterId),
    );
  }

  @override
  Future<void> saveTopicStatus(ChapterStatusModel status) async {
    await _statusBox.put(status.id, status);
  }
}
