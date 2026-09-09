import 'package:equatable/equatable.dart';
import 'package:quiz_master/features/topic/domain/entities/chapter.dart';

sealed class TopicEvent extends Equatable {
  const TopicEvent();

  @override
  List<Object?> get props => [];
}

class TopicBootstrapped extends TopicEvent {}

class TopicReloadRequested extends TopicEvent {}

class ChapterStatusChanged extends TopicEvent {
  final String topicId;
  final String chapterId;
  final ChapterStatus status;

  const ChapterStatusChanged({
    required this.topicId,
    required this.chapterId,
    required this.status,
  });

  @override
  List<Object?> get props => [topicId, chapterId, status];
}
