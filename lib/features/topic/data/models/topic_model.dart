import 'package:quiz_master/features/topic/data/models/chapter_model.dart';
import 'package:quiz_master/features/topic/domain/entities/topic.dart';
import 'package:quiz_master/features/topic/domain/entities/chapter.dart';

class TopicModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String icon;
  final int estimatedHours;
  final String difficulty;
  final List<ChapterModel> chapters;

  const TopicModel({
    required this.id,
    required this.title,
    this.description = '',
    this.category = '',
    this.icon = 'route',
    this.estimatedHours = 0,
    this.difficulty = 'Beginner',
    this.chapters = const [],
  });

  factory TopicModel.fromMap(Map<String, dynamic> map) {
    return TopicModel(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      category: map['category'] as String? ?? '',
      icon: map['icon'] as String? ?? 'route',
      estimatedHours: (map['estimatedHours'] as num? ?? 0).toInt(),
      difficulty: map['difficulty'] as String? ?? 'Beginner',
      chapters:
          ((map['chapters'] ?? map['topics']) as List<dynamic>? ?? const [])
              .map(
                (chapter) =>
                    ChapterModel.fromMap(chapter as Map<String, dynamic>),
              )
              .toList(),
    );
  }

  Topic toEntity({Map<String, ChapterStatus> chapterStatuses = const {}}) {
    return Topic(
      id: id,
      title: title,
      description: description,
      category: category,
      icon: icon,
      estimatedHours: estimatedHours,
      difficulty: difficulty,
      chapters: chapters
          .map(
            (chapter) =>
                chapter.toEntity(overriddenStatus: chapterStatuses[chapter.id]),
          )
          .toList(),
    );
  }
}
