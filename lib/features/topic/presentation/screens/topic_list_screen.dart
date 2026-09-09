import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';
import 'package:quiz_master/core/router/app_router.dart';
import 'package:quiz_master/core/ui/widgets/app_backgrounds.dart';
import 'package:quiz_master/features/topic/domain/entities/chapter.dart';
import 'package:quiz_master/features/topic/domain/entities/topic.dart';
import 'package:quiz_master/features/topic/presentation/bloc/topic_bloc.dart';
import 'package:quiz_master/features/topic/presentation/bloc/topic_state.dart';
import 'package:quiz_master/features/topic/presentation/constants/topic_strings.dart';
import 'package:quiz_master/features/topic/presentation/widgets/topic_continue_card.dart';
import 'package:quiz_master/features/topic/presentation/widgets/topic_filter_toolbar.dart';
import 'package:quiz_master/features/topic/presentation/widgets/topic_grid.dart';
import 'package:quiz_master/features/topic/presentation/widgets/topic_list_stats.dart';
import 'package:quiz_master/features/topic/presentation/widgets/topic_section_header.dart';
import 'package:quiz_master/features/topic/presentation/widgets/topic_sort_option.dart';
import 'package:quiz_master/features/topic/presentation/widgets/topic_visuals.dart';

class TopicListScreen extends StatefulWidget {
  const TopicListScreen({super.key});

  @override
  State<TopicListScreen> createState() => _TopicListScreenState();
}

class _TopicListScreenState extends State<TopicListScreen> {
  String _selectedCategory = TopicStrings.allCategory;
  TopicSortOption _selectedSort = TopicSortOption.recommended;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      appBar: AppBar(
        backgroundColor: context.colors.surface,
        foregroundColor: context.colors.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          TopicStrings.learningPaths,
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: AppHubBackground(
        child: BlocBuilder<TopicBloc, TopicState>(
          builder: (context, state) {
            if (state.isLoading && state.topics.isEmpty) {
              return Center(
                child: CircularProgressIndicator(
                  color: context.colors.secondary,
                ),
              );
            }

            if (state.error != null && state.topics.isEmpty) {
              return Center(
                child: Text(
                  'Topics could not be loaded.',
                  style: TextStyle(color: context.colors.onSurface),
                ),
              );
            }

            final categories = _categoriesFromTopics(state.topics);
            if (_selectedCategory != TopicStrings.allCategory &&
                !categories.contains(_selectedCategory)) {
              _selectedCategory = TopicStrings.allCategory;
            }

            final visibleTopics = _sortTopics(
              _selectedCategory == TopicStrings.allCategory
                  ? state.topics
                  : state.topics
                        .where((topic) => topic.category == _selectedCategory)
                        .toList(growable: false),
            );
            final resumeData = _findResumeChapter(state.topics);

            return Stack(
              children: [
                CustomScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      sliver: SliverToBoxAdapter(
                        child: TopicListStats(topics: state.topics),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      sliver: SliverToBoxAdapter(
                        child: TopicFilterToolbar(
                          allCategoryLabel: TopicStrings.allCategory,
                          categories: [TopicStrings.allCategory, ...categories],
                          selectedCategory: _selectedCategory,
                          selectedSort: _selectedSort,
                          topics: state.topics,
                          onCategoryChanged: (value) {
                            setState(() => _selectedCategory = value);
                          },
                          onSortChanged: (value) {
                            setState(() => _selectedSort = value);
                          },
                        ),
                      ),
                    ),
                    if (visibleTopics.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            'No topics in this category yet.',
                            style: TextStyle(
                              color: context.appColors.onDecorativeMuted,
                            ),
                          ),
                        ),
                      )
                    else
                      ..._buildTopicSections(
                        topics: visibleTopics,
                        categories: categories,
                      ),
                    SliverToBoxAdapter(
                      child: SizedBox(height: resumeData == null ? 32 : 132),
                    ),
                  ],
                ),
                if (resumeData != null)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 10,
                    child: SafeArea(
                      top: false,
                      child: TopicContinueCard(
                        topic: resumeData.topic,
                        chapter: resumeData.chapter,
                        onContinue: () => context.push(
                          AppRoutes.chapter(
                            topicId: resumeData.topic.id,
                            chapterId: resumeData.chapter.id,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildTopicSections({
    required List<Topic> topics,
    required List<String> categories,
  }) {
    final visibleCategories = _selectedCategory == TopicStrings.allCategory
        ? categories
        : [_selectedCategory];

    return [
      for (final category in visibleCategories)
        if (topics.any((topic) => topic.category == category)) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
            sliver: SliverToBoxAdapter(
              child: TopicSectionHeader(
                title: category,
                icon: iconForCategory(category, topics),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: TopicGrid(
              topics: topics
                  .where((topic) => topic.category == category)
                  .toList(growable: false),
            ),
          ),
        ],
    ];
  }

  List<Topic> _sortTopics(List<Topic> source) {
    final topics = List<Topic>.of(source);
    switch (_selectedSort) {
      case TopicSortOption.recommended:
        return topics;
      case TopicSortOption.titleAscending:
        topics.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
      case TopicSortOption.progressDescending:
        topics.sort((a, b) => b.progress.compareTo(a.progress));
      case TopicSortOption.chaptersDescending:
        topics.sort((a, b) => b.chapters.length.compareTo(a.chapters.length));
      case TopicSortOption.durationAscending:
        topics.sort((a, b) => a.estimatedHours.compareTo(b.estimatedHours));
    }
    return topics;
  }

  List<String> _categoriesFromTopics(List<Topic> topics) {
    final categories = {
      for (final topic in topics)
        if (topic.category.trim().isNotEmpty) topic.category.trim(),
    }.toList()..sort();
    return categories;
  }

  ResumeChapterData? _findResumeChapter(List<Topic> topics) {
    for (final topic in topics) {
      for (final chapter in topic.chapters) {
        if (chapter.status == ChapterStatus.inProgress) {
          return ResumeChapterData(topic: topic, chapter: chapter);
        }
      }
    }
    for (final topic in topics) {
      final chapter = topic.currentChapter;
      if (chapter != null) {
        return ResumeChapterData(topic: topic, chapter: chapter);
      }
    }
    return null;
  }
}
