import 'package:equatable/equatable.dart';

enum ChapterStatus { locked, notStarted, inProgress, completed }

class Chapter extends Equatable {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String markdownContent;
  final int estimatedMinutes;
  final ChapterStatus status;
  final List<String> quizIds;
  final List<String> tags;

  const Chapter({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.description = '',
    this.markdownContent = '',
    this.estimatedMinutes = 0,
    this.status = ChapterStatus.notStarted,
    this.quizIds = const [],
    this.tags = const [],
  });

  String get contentMarkdown => markdownContent;

  Chapter copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? description,
    String? markdownContent,
    int? estimatedMinutes,
    ChapterStatus? status,
    List<String>? quizIds,
    List<String>? tags,
  }) {
    return Chapter(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      markdownContent: markdownContent ?? this.markdownContent,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      status: status ?? this.status,
      quizIds: quizIds ?? this.quizIds,
      tags: tags ?? this.tags,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    subtitle,
    description,
    markdownContent,
    estimatedMinutes,
    status,
    quizIds,
    tags,
  ];
}
