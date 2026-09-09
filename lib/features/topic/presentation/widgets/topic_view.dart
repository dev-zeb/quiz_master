import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';
import 'package:quiz_master/features/topic/domain/entities/chapter.dart';
import 'package:quiz_master/features/topic/domain/entities/topic.dart';
import 'package:quiz_master/features/topic/presentation/widgets/chapter_node_widget.dart';
import 'package:quiz_master/features/topic/presentation/widgets/serpentine_connector.dart';

class TopicView extends StatefulWidget {
  final Topic topic;
  final void Function(Chapter chapter)? onChapterTap;

  const TopicView({super.key, required this.topic, this.onChapterTap});

  @override
  State<TopicView> createState() => _TopicViewState();
}

class _TopicViewState extends State<TopicView> {
  static const double _nodeExtent = 150;
  static const double _connectorExtent = 96;

  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToCurrentChapter(),
    );
  }

  @override
  void didUpdateWidget(covariant TopicView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.topic.id != widget.topic.id ||
        oldWidget.topic.currentChapter?.id != widget.topic.currentChapter?.id) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToCurrentChapter(),
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToCurrentChapter() {
    if (!_scrollController.hasClients || widget.topic.chapters.isEmpty) return;

    final targetIndex = _targetChapterIndex(widget.topic.chapters);
    final estimatedOffset = targetIndex * (_nodeExtent + _connectorExtent) - 90;
    final targetOffset = estimatedOffset
        .clamp(0.0, _scrollController.position.maxScrollExtent)
        .toDouble();

    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
    );
  }

  int _targetChapterIndex(List<Chapter> chapters) {
    final inProgress = chapters.indexWhere(
      (chapter) => chapter.status == ChapterStatus.inProgress,
    );
    if (inProgress >= 0) return inProgress;

    final available = chapters.indexWhere(
      (chapter) => chapter.status == ChapterStatus.notStarted,
    );
    if (available >= 0) return available;

    final lastCompleted = chapters.lastIndexWhere(
      (chapter) => chapter.status == ChapterStatus.completed,
    );
    return lastCompleted >= 0 ? lastCompleted : 0;
  }

  @override
  Widget build(BuildContext context) {
    final chapters = widget.topic.chapters;
    if (chapters.isEmpty) {
      return Center(
        child: Text(
          'No chapters in this topic yet.',
          style: TextStyle(color: context.appColors.onDecorativeMuted),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      cacheExtent: 900,
      itemCount: chapters.length * 2 - 1,
      itemBuilder: (context, index) {
        if (index.isOdd) {
          final previousIndex = index ~/ 2;
          final previous = chapters[previousIndex];
          final next = chapters[previousIndex + 1];
          final isCompleted =
              previous.status == ChapterStatus.completed &&
              next.status == ChapterStatus.completed;
          final isActive =
              previous.status == ChapterStatus.completed &&
              next.status != ChapterStatus.locked &&
              next.status != ChapterStatus.completed;

          return SerpentineConnector(
            startFromLeft: previousIndex.isEven,
            isCompleted: isCompleted,
            isActive: isActive,
            height: _connectorExtent,
          );
        }

        final chapterIndex = index ~/ 2;
        final chapter = chapters[chapterIndex];
        final alignLeft = chapterIndex.isEven;

        return SizedBox(
          height: _nodeExtent,
          child: Align(
            alignment: alignLeft ? Alignment.centerLeft : Alignment.centerRight,
            child: ChapterNodeWidget(
              chapter: chapter,
              onTap: widget.onChapterTap == null
                  ? null
                  : () => widget.onChapterTap!(chapter),
            ),
          ),
        );
      },
    );
  }
}
