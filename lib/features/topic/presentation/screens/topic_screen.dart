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
import 'package:quiz_master/features/topic/presentation/widgets/topic_summary_bar.dart';
import 'package:quiz_master/features/topic/presentation/widgets/topic_view.dart';

class TopicScreen extends StatelessWidget {
  final String topicId;

  const TopicScreen({super.key, required this.topicId});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      TopicBloc,
      TopicState,
      ({bool isLoading, Topic? topic})
    >(
      selector: (state) =>
          (isLoading: state.isLoading, topic: state.topicById(topicId)),
      builder: (context, selected) {
        final topic = selected.topic;

        if (selected.isLoading && topic == null) {
          return Scaffold(
            backgroundColor: context.colors.surface,
            body: Center(
              child: CircularProgressIndicator(color: context.colors.secondary),
            ),
          );
        }

        if (topic == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Topic')),
            body: const Center(child: Text('Topic not found.')),
          );
        }

        return Scaffold(
          backgroundColor: context.colors.surface,
          appBar: AppBar(
            backgroundColor: context.colors.surface,
            foregroundColor: context.colors.onSurface,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            title: Text(
              topic.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          body: Stack(
            children: [
              const Positioned.fill(
                child: AppSkillTreeBackground(child: SizedBox.expand()),
              ),
              Column(
                children: [
                  TopicSummaryBar(topic: topic),
                  Expanded(
                    child: TopicView(
                      topic: topic,
                      onChapterTap: (chapter) =>
                          _openChapter(context, topic, chapter),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _openChapter(BuildContext context, Topic topic, Chapter chapter) {
    if (chapter.status == ChapterStatus.locked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complete the previous chapter to unlock this one.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    context.push(AppRoutes.chapter(topicId: topic.id, chapterId: chapter.id));
  }
}
