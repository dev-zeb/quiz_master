import 'package:equatable/equatable.dart';
import 'package:quiz_master/features/topic/domain/entities/topic.dart';

class TopicState extends Equatable {
  final bool isLoading;
  final List<Topic> topics;
  final Object? error;

  const TopicState({required this.isLoading, required this.topics, this.error});

  factory TopicState.initial() => const TopicState(isLoading: true, topics: []);

  TopicState copyWith({bool? isLoading, List<Topic>? topics, Object? error}) {
    return TopicState(
      isLoading: isLoading ?? this.isLoading,
      topics: topics ?? this.topics,
      error: error,
    );
  }

  Topic? topicById(String id) {
    for (final topic in topics) {
      if (topic.id == id) return topic;
    }
    return null;
  }

  @override
  List<Object?> get props => [isLoading, topics, error];
}
