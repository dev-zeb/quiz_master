import 'package:quiz_master/features/topic/domain/entities/chapter.dart';

class ChapterModel {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String markdownContent;
  final int estimatedMinutes;
  final String status;
  final List<String> quizIds;
  final List<String> tags;

  const ChapterModel({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.description = '',
    this.markdownContent = '',
    this.estimatedMinutes = 0,
    this.status = 'notStarted',
    this.quizIds = const [],
    this.tags = const [],
  });

  factory ChapterModel.fromMap(Map<String, dynamic> map) {
    return ChapterModel(
      id: map['id'] as String,
      title: map['title'] as String,
      subtitle: map['subtitle'] as String? ?? '',
      description: map['description'] as String? ?? '',
      markdownContent:
          (map['markdownContent'] ?? map['contentMarkdown']) as String? ?? '',
      estimatedMinutes: (map['estimatedMinutes'] as num? ?? 0).toInt(),
      status: map['status'] as String? ?? 'notStarted',
      quizIds: List<String>.from(map['quizIds'] as List<dynamic>? ?? const []),
      tags: List<String>.from(map['tags'] as List<dynamic>? ?? const []),
    );
  }

  Chapter toEntity({ChapterStatus? overriddenStatus}) {
    return Chapter(
      id: id,
      title: title,
      subtitle: subtitle,
      description: description,
      markdownContent: markdownContent,
      estimatedMinutes: estimatedMinutes,
      status: overriddenStatus ?? ChapterStatusX.fromName(status),
      quizIds: quizIds,
      tags: tags,
    );
  }
}

extension ChapterStatusX on ChapterStatus {
  String get storageName {
    return switch (this) {
      ChapterStatus.locked => 'locked',
      ChapterStatus.notStarted => 'notStarted',
      ChapterStatus.inProgress => 'inProgress',
      ChapterStatus.completed => 'completed',
    };
  }

  static ChapterStatus fromName(String? value) {
    switch (value) {
      case 'locked':
        return ChapterStatus.locked;
      case 'available':
      case 'notStarted':
        return ChapterStatus.notStarted;
      case 'inProgress':
        return ChapterStatus.inProgress;
      case 'completed':
        return ChapterStatus.completed;
      default:
        return ChapterStatus.notStarted;
    }
  }
}
