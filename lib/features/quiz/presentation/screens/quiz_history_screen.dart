import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:quiz_master/core/ui/widgets/custom_app_bar.dart';
import 'package:quiz_master/core/ui/widgets/empty_list_widget.dart';
import 'package:quiz_master/features/auth/presentation/controllers/auth_controller.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz_play_record.dart';
import 'package:quiz_master/features/quiz/presentation/providers/quiz_provider.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_list_screen.dart';

class QuizHistoryScreen extends ConsumerWidget {
  const QuizHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;

    // Pull summary records instead of full QuizHistory
    final List<QuizPlayRecord> records =
        ref.watch(quizNotifierProvider.notifier).getQuizPlayRecords();

    // Sort by playedAt descending
    records.sort((a, b) => b.playedAt.compareTo(a.playedAt));

    return Scaffold(
      appBar: customAppBar(
        context: context,
        ref: ref,
        title: 'Quiz Play History',
        hasBackButton: true,
        user: ref.watch(currentUserProvider),
      ),
      body: records.isEmpty
          ? EmptyListWidget(
              iconData: Icons.history_toggle_off_rounded,
              title: "No Quiz History Yet",
              description:
                  "Start playing quizzes and your history will appear here.",
              buttonIcon: Icons.add,
              buttonText: "Play a Quiz",
              buttonTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const QuizListScreen(),
                  ),
                );
              },
            )
          : Padding(
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                bottom: 20,
              ),
              child: ListView.separated(
                itemCount: records.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, idx) {
                  final record = records[idx];
                  return _QuizPlayRecordListItem(
                    record: record,
                    colorScheme: colorScheme,
                  );
                },
              ),
            ),
    );
  }
}

/// Simple, compact card for one quiz play record.
class _QuizPlayRecordListItem extends StatelessWidget {
  const _QuizPlayRecordListItem({
    required this.record,
    required this.colorScheme,
  });

  final QuizPlayRecord record;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d, y – h:mm a').format(record.playedAt);

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: colorScheme.primaryContainer,
          child: Icon(
            Icons.quiz_outlined,
            color: colorScheme.primary,
          ),
        ),
        title: Text(
          record.quizTitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '$dateStr',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Score: ${record.scorePercent.toStringAsFixed(1)}%  •  '
              '${record.correctAnswers}/${record.totalQuestions} correct',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.secondary,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
        // If you ever want a detail page later, you can add onTap here.
        onTap: null,
      ),
    );
  }
}
