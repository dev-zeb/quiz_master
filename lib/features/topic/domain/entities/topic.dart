import 'package:equatable/equatable.dart';
import 'package:quiz_master/features/topic/domain/entities/chapter.dart';

class Topic extends Equatable {
  final String id;
  final String title;
  final String description;
  final String category;
  final String icon;
  final int estimatedHours;
  final String difficulty;
  final List<Chapter> chapters;

  const Topic({
    required this.id,
    required this.title,
    this.description = '',
    this.category = '',
    this.icon = 'route',
    this.estimatedHours = 0,
    this.difficulty = 'Beginner',
    required this.chapters,
  });

  int get completedCount {
    return chapters
        .where((chapter) => chapter.status == ChapterStatus.completed)
        .length;
  }

  int get completedChapterCount => completedCount;

  int get remainingCount => chapters.length - completedCount;

  int get unlockedTopicCount {
    return chapters
        .where((chapter) => chapter.status != ChapterStatus.locked)
        .length;
  }

  double get progress {
    if (chapters.isEmpty) return 0;
    return completedCount / chapters.length;
  }

  int get progressPercentage => (progress * 100).round();

  Chapter? get currentChapter {
    for (final chapter in chapters) {
      if (chapter.status == ChapterStatus.inProgress) return chapter;
    }
    for (final chapter in chapters) {
      if (chapter.status == ChapterStatus.notStarted) return chapter;
    }
    return null;
  }

  Chapter? get nextChapter {
    final current = currentChapter;
    if (current == null) return null;

    final currentIndex = chapters.indexWhere(
      (chapter) => chapter.id == current.id,
    );
    if (currentIndex == -1) return null;

    for (var i = currentIndex + 1; i < chapters.length; i++) {
      final chapter = chapters[i];
      if (chapter.status == ChapterStatus.notStarted ||
          chapter.status == ChapterStatus.inProgress) {
        return chapter;
      }
    }
    return null;
  }

  Chapter? chapterById(String id) {
    for (final chapter in chapters) {
      if (chapter.id == id) return chapter;
    }
    return null;
  }

  Topic copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? icon,
    int? estimatedHours,
    String? difficulty,
    List<Chapter>? chapters,
  }) {
    return Topic(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      icon: icon ?? this.icon,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      difficulty: difficulty ?? this.difficulty,
      chapters: chapters ?? this.chapters,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    category,
    icon,
    estimatedHours,
    difficulty,
    chapters,
  ];
}
