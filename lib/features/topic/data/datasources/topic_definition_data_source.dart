import 'package:quiz_master/features/topic/data/models/topic_model.dart';
import 'package:quiz_master/features/topic/data/sample/topic_sample_data.dart';

abstract class TopicDefinitionDataSource {
  List<TopicModel> getTopics();

  TopicModel? getTopicById(String id);
}

class SampleTopicDefinitionDataSource implements TopicDefinitionDataSource {
  @override
  List<TopicModel> getTopics() {
    return TopicSampleData.topicDefinitions
        .map(TopicModel.fromMap)
        .toList(growable: false);
  }

  @override
  TopicModel? getTopicById(String id) {
    for (final topic in getTopics()) {
      if (topic.id == id) return topic;
    }
    return null;
  }
}
