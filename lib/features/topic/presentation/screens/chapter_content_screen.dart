import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz_master/core/theme/app_radius.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';
import 'package:quiz_master/features/quiz/presentation/bloc/quiz_bloc.dart';
import 'package:quiz_master/features/topic/domain/entities/topic.dart';
import 'package:quiz_master/features/topic/domain/entities/chapter.dart';
import 'package:quiz_master/features/topic/presentation/bloc/topic_bloc.dart';
import 'package:quiz_master/features/topic/presentation/bloc/topic_event.dart';
import 'package:quiz_master/features/topic/presentation/bloc/topic_state.dart';

class ChapterContentScreen extends StatefulWidget {
  final String topicId;
  final String chapterId;

  const ChapterContentScreen({
    super.key,
    required this.topicId,
    required this.chapterId,
  });

  @override
  State<ChapterContentScreen> createState() => _ChapterContentScreenState();
}

class _ChapterContentScreenState extends State<ChapterContentScreen> {
  bool _isBookmarked = false;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      TopicBloc,
      TopicState,
      ({bool isLoading, Topic? topic})
    >(
      selector: (state) =>
          (isLoading: state.isLoading, topic: state.topicById(widget.topicId)),
      builder: (context, selected) {
        final topic = selected.topic;
        final chapter = topic?.chapterById(widget.chapterId);

        if (selected.isLoading && chapter == null) {
          return Scaffold(
            backgroundColor: context.colors.surface,
            body: Center(
              child: CircularProgressIndicator(color: context.colors.secondary),
            ),
          );
        }

        if (topic == null || chapter == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Chapter')),
            body: const Center(child: Text('Chapter not found.')),
          );
        }

        final extras = _LearningExtras.fromChapter(chapter);

        return Scaffold(
          backgroundColor: context.appColors.learningSurface,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              _TopicHeroSliver(
                topic: topic,
                chapter: chapter,
                isBookmarked: _isBookmarked,
                onBookmark: _toggleBookmark,
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                sliver: SliverList(
                  delegate: SliverChildListDelegate.fixed([
                    _ActionPanel(
                      chapter: chapter,
                      onStatusChanged: (status) =>
                          _changeStatus(context, chapter, status),
                      onBookmark: _toggleBookmark,
                      isBookmarked: _isBookmarked,
                      onTakeQuiz: chapter.quizIds.isEmpty
                          ? null
                          : () => _takeQuiz(context, chapter),
                    ),
                    const SizedBox(height: 18),
                    _ContentSection(
                      title: 'Learn',
                      icon: Icons.menu_book_rounded,
                      child: _MarkdownLearningView(
                        markdown: chapter.markdownContent,
                        fallbackTitle: chapter.title,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _ContentSection(
                      title: 'Code Blocks',
                      icon: Icons.terminal_rounded,
                      child: _CodeBlocksView(chapter: chapter),
                    ),
                    const SizedBox(height: 18),
                    _LearningListSection(
                      title: 'Tips',
                      icon: Icons.lightbulb_rounded,
                      color: context.appColors.warning,
                      items: extras.tips,
                    ),
                    const SizedBox(height: 18),
                    _LearningListSection(
                      title: 'Common Mistakes',
                      icon: Icons.warning_amber_rounded,
                      color: context.colors.error,
                      items: extras.commonMistakes,
                    ),
                    const SizedBox(height: 18),
                    _LearningListSection(
                      title: 'Interview Questions',
                      icon: Icons.record_voice_over_rounded,
                      color: context.appColors.info,
                      items: extras.interviewQuestions,
                    ),
                    const SizedBox(height: 18),
                    _LearningListSection(
                      title: 'Practice Tasks',
                      icon: Icons.task_alt_rounded,
                      color: context.appColors.success,
                      items: extras.practiceTasks,
                    ),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _toggleBookmark() {
    setState(() => _isBookmarked = !_isBookmarked);
  }

  void _changeStatus(
    BuildContext context,
    Chapter chapter,
    ChapterStatus status,
  ) {
    final wasCompleted = chapter.status == ChapterStatus.completed;
    context.read<TopicBloc>().add(
      ChapterStatusChanged(
        topicId: widget.topicId,
        chapterId: chapter.id,
        status: status,
      ),
    );
    if (status == ChapterStatus.completed && !wasCompleted) {
      _showCompletionCelebration(context, chapter);
    }
  }

  void _takeQuiz(BuildContext context, Chapter chapter) {
    for (final quizId in chapter.quizIds) {
      final quiz = context.read<QuizBloc>().getQuizById(quizId);
      if (quiz != null) {
        context.push('/play', extra: quiz);
        return;
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Linked quiz is not available yet.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

void _showCompletionCelebration(BuildContext context, Chapter chapter) {
  showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Topic completed',
    barrierColor: context.appColors.shadow.withValues(alpha: 0.54),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (context, animation, secondaryAnimation) {
      return Center(child: _CompletionCelebration(chapter: chapter));
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _CompletionCelebration extends StatelessWidget {
  final Chapter chapter;

  const _CompletionCelebration({required this.chapter});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 310,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              context.appColors.surfaceStrong,
              context.appColors.accentPurple,
              context.appColors.success.withValues(alpha: 0.42),
            ],
          ),
          border: Border.all(color: context.appColors.decorativeBorder),
          boxShadow: [
            BoxShadow(
              color: context.colors.secondary.withValues(alpha: 0.26),
              blurRadius: 32,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 94,
                  height: 94,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.appColors.warning.withValues(alpha: 0.16),
                    boxShadow: [
                      BoxShadow(
                        color: context.appColors.warning.withValues(
                          alpha: 0.34,
                        ),
                        blurRadius: 28,
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: <Color>[
                        context.appColors.warning,
                        context.colors.secondary,
                      ],
                    ),
                  ),
                  child: Icon(
                    Icons.workspace_premium_rounded,
                    color: context.colors.onTertiary,
                    size: 38,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Quest Complete',
              style: context.textTheme.headlineSmall?.copyWith(
                color: context.appColors.onDecorative,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              chapter.title,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.appColors.onDecorativeMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: context.appColors.decorativeSurface,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: context.appColors.decorativeBorder),
              ),
              child: Text(
                '+100 XP | Achievement unlocked',
                style: TextStyle(
                  color: context.appColors.warning,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: context.appColors.warning,
                foregroundColor: context.colors.onTertiary,
                textStyle: const TextStyle(fontWeight: FontWeight.w900),
              ),
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicHeroSliver extends StatelessWidget {
  final Topic topic;
  final Chapter chapter;
  final bool isBookmarked;
  final VoidCallback onBookmark;

  const _TopicHeroSliver({
    required this.topic,
    required this.chapter,
    required this.isBookmarked,
    required this.onBookmark,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      stretch: true,
      expandedHeight: 300,
      foregroundColor: context.appColors.onDecorative,
      backgroundColor: context.appColors.codeSurface,
      actions: [
        IconButton(
          tooltip: 'Bookmark',
          onPressed: onBookmark,
          icon: Icon(
            isBookmarked
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsetsDirectional.only(
          start: 56,
          end: 18,
          bottom: 16,
        ),
        title: Text(
          chapter.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                context.appColors.surfaceStrong,
                context.appColors.accentPurple,
                context.appColors.success.withValues(alpha: 0.42),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 72, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeroPill(label: topic.title),
                  const Spacer(),
                  Text(
                    chapter.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: context.appColors.onDecorative,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    chapter.subtitle.isEmpty
                        ? chapter.description
                        : chapter.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyLarge?.copyWith(
                      color: context.appColors.onDecorativeMuted,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _HeroPill(
                        icon: Icons.timer_rounded,
                        label: '${chapter.estimatedMinutes} min read',
                      ),
                      _HeroPill(
                        icon: Icons.track_changes_rounded,
                        label: _statusLabel(chapter.status),
                      ),
                      if (chapter.tags.isNotEmpty)
                        _HeroPill(
                          icon: Icons.sell_rounded,
                          label: chapter.tags.take(2).join(' / '),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionPanel extends StatelessWidget {
  final Chapter chapter;
  final bool isBookmarked;
  final ValueChanged<ChapterStatus> onStatusChanged;
  final VoidCallback onBookmark;
  final VoidCallback? onTakeQuiz;

  const _ActionPanel({
    required this.chapter,
    required this.isBookmarked,
    required this.onStatusChanged,
    required this.onBookmark,
    this.onTakeQuiz,
  });

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Study Controls',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: context.appColors.learningText,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _StatusButton(
                label: 'Mark Complete',
                icon: Icons.check_circle_rounded,
                selected: chapter.status == ChapterStatus.completed,
                color: context.appColors.success,
                onPressed: () => onStatusChanged(ChapterStatus.completed),
              ),
              _StatusButton(
                label: 'Mark In Progress',
                icon: Icons.bolt_rounded,
                selected: chapter.status == ChapterStatus.inProgress,
                color: context.appColors.warning,
                onPressed: () => onStatusChanged(ChapterStatus.inProgress),
              ),
              _StatusButton(
                label: 'Mark Not Started',
                icon: Icons.radio_button_unchecked_rounded,
                selected: chapter.status == ChapterStatus.notStarted,
                color: context.appColors.info,
                onPressed: () => onStatusChanged(ChapterStatus.notStarted),
              ),
              _StatusButton(
                label: isBookmarked ? 'Bookmarked' : 'Bookmark',
                icon: isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                selected: isBookmarked,
                color: context.appColors.accentPurple,
                onPressed: onBookmark,
              ),
              if (onTakeQuiz != null)
                _StatusButton(
                  label: 'Take Quiz',
                  icon: Icons.quiz_rounded,
                  selected: false,
                  color: context.colors.error,
                  onPressed: onTakeQuiz!,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContentSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _ContentSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(title: title, icon: icon),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _MarkdownLearningView extends StatelessWidget {
  final String markdown;
  final String fallbackTitle;

  const _MarkdownLearningView({
    required this.markdown,
    required this.fallbackTitle,
  });

  @override
  Widget build(BuildContext context) {
    final blocks = _MarkdownBlock.parse(markdown);
    if (blocks.isEmpty) {
      return Text(
        '$fallbackTitle is a practical topic. Read the concept, build a tiny example, then explain the result in your own words.',
        style: _bodyStyle(context),
      );
    }

    return SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final block in blocks)
            if (!block.isCode) _MarkdownBlockWidget(block: block),
        ],
      ),
    );
  }
}

class _CodeBlocksView extends StatelessWidget {
  final Chapter chapter;

  const _CodeBlocksView({required this.chapter});

  @override
  Widget build(BuildContext context) {
    final codeBlocks = _MarkdownBlock.parse(
      chapter.markdownContent,
    ).where((block) => block.isCode).toList(growable: false);

    final blocks = codeBlocks.isEmpty
        ? [_MarkdownBlock.code(_fallbackCodeFor(chapter))]
        : codeBlocks;

    return Column(
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          _CodeBlock(code: blocks[i].text),
          if (i != blocks.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _LearningListSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> items;

  const _LearningListSection({
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(title: title, icon: icon),
          const SizedBox(height: 12),
          for (var i = 0; i < items.length; i++) ...[
            _LearningListItem(index: i + 1, text: items[i], color: color),
            if (i != items.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  final Widget child;

  const _SurfaceCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.appColors.learningSurface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: context.appColors.learningBorder),
        boxShadow: [
          BoxShadow(
            color: context.appColors.shadow.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: context.appColors.codeSurface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: context.colors.secondary, size: 19),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: context.appColors.learningText,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onPressed;

  const _StatusButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: selected ? color : color.withValues(alpha: 0.1),
        foregroundColor: selected ? context.appColors.onDecorative : color,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w900,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  final IconData? icon;
  final String label;

  const _HeroPill({this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: context.appColors.decorativeSurface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: context.appColors.decorativeBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: context.colors.secondary, size: 15),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: context.textTheme.labelMedium?.copyWith(
              color: context.appColors.onDecorative,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _LearningListItem extends StatelessWidget {
  final int index;
  final String text;
  final Color color;

  const _LearningListItem({
    required this.index,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$index',
            style: TextStyle(color: color, fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: _bodyStyle(context))),
      ],
    );
  }
}

class _MarkdownBlockWidget extends StatelessWidget {
  final _MarkdownBlock block;

  const _MarkdownBlockWidget({required this.block});

  @override
  Widget build(BuildContext context) {
    if (block.level == 1 || block.level == 2) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          block.text,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: context.appColors.learningText,
            fontWeight: FontWeight.w900,
          ),
        ),
      );
    }

    if (block.isBullet) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Icon(Icons.circle, size: 7, color: context.appColors.info),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(block.text, style: _bodyStyle(context))),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(block.text, style: _bodyStyle(context)),
    );
  }
}

class _CodeBlock extends StatelessWidget {
  final String code;

  const _CodeBlock({required this.code});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.appColors.codeSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.appColors.codeBorder),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SelectableText(
          code,
          style: TextStyle(
            color: context.appColors.codeText,
            fontFamily: 'monospace',
            fontSize: 13,
            height: 1.45,
          ),
        ),
      ),
    );
  }
}

class _MarkdownBlock {
  final String text;
  final int level;
  final bool isBullet;
  final bool isCode;

  const _MarkdownBlock({
    required this.text,
    this.level = 0,
    this.isBullet = false,
  }) : isCode = false;

  const _MarkdownBlock.code(String code)
    : text = code,
      level = 0,
      isBullet = false,
      isCode = true;

  static List<_MarkdownBlock> parse(String markdown) {
    final blocks = <_MarkdownBlock>[];
    final lines = markdown.split('\n');
    final paragraph = StringBuffer();
    final code = StringBuffer();
    var inCode = false;

    void flushParagraph() {
      final text = paragraph.toString().trim();
      if (text.isNotEmpty) {
        blocks.add(_MarkdownBlock(text: text));
        paragraph.clear();
      }
    }

    for (final rawLine in lines) {
      final line = rawLine.trimRight();
      final trimmed = line.trim();

      if (trimmed.startsWith('```')) {
        if (inCode) {
          blocks.add(_MarkdownBlock.code(code.toString().trimRight()));
          code.clear();
          inCode = false;
        } else {
          flushParagraph();
          inCode = true;
        }
        continue;
      }

      if (inCode) {
        code.writeln(rawLine);
        continue;
      }

      if (trimmed.isEmpty) {
        flushParagraph();
      } else if (trimmed.startsWith('## ')) {
        flushParagraph();
        blocks.add(_MarkdownBlock(text: trimmed.substring(3), level: 2));
      } else if (trimmed.startsWith('# ')) {
        flushParagraph();
        blocks.add(_MarkdownBlock(text: trimmed.substring(2), level: 1));
      } else if (trimmed.startsWith('- ')) {
        flushParagraph();
        blocks.add(_MarkdownBlock(text: trimmed.substring(2), isBullet: true));
      } else {
        if (paragraph.isNotEmpty) paragraph.write(' ');
        paragraph.write(trimmed);
      }
    }

    if (inCode && code.isNotEmpty) {
      blocks.add(_MarkdownBlock.code(code.toString().trimRight()));
    }
    flushParagraph();
    return blocks;
  }
}

class _LearningExtras {
  final List<String> tips;
  final List<String> commonMistakes;
  final List<String> interviewQuestions;
  final List<String> practiceTasks;

  const _LearningExtras({
    required this.tips,
    required this.commonMistakes,
    required this.interviewQuestions,
    required this.practiceTasks,
  });

  factory _LearningExtras.fromChapter(Chapter chapter) {
    return _LearningExtras(
      tips: [
        'Focus on the mental model before memorizing syntax.',
        'Build one tiny example immediately after reading the concept.',
        'Use the tags (${chapter.tags.isEmpty ? chapter.title : chapter.tags.join(', ')}) to connect this chapter to nearby skills.',
      ],
      commonMistakes: [
        'Reading passively without testing the idea in code.',
        'Skipping edge cases because the first example works.',
        'Moving on before you can explain ${chapter.title} in plain language.',
      ],
      interviewQuestions: [
        'What problem does ${chapter.title} solve?',
        'When would you avoid this approach?',
        'How would you teach ${chapter.title} to a beginner?',
      ],
      practiceTasks: [
        'Write a minimal example that uses ${chapter.title}.',
        'Add one variation that intentionally breaks, then fix it.',
        'Summarize the lesson in three bullet points after practicing.',
      ],
    );
  }
}

String _fallbackCodeFor(Chapter chapter) {
  return '''
// Practice sketch for ${chapter.title}
void main() {
  final concept = '${chapter.title}';
  print('Explore: \$concept');
}
'''
      .trim();
}

String _statusLabel(ChapterStatus status) {
  return switch (status) {
    ChapterStatus.locked => 'Locked',
    ChapterStatus.notStarted => 'Not started',
    ChapterStatus.inProgress => 'In progress',
    ChapterStatus.completed => 'Completed',
  };
}

TextStyle _bodyStyle(BuildContext context) {
  return context.textTheme.bodyLarge?.copyWith(
        color: context.appColors.learningText,
        height: 1.62,
      ) ??
      TextStyle(color: context.appColors.learningText, height: 1.62);
}
