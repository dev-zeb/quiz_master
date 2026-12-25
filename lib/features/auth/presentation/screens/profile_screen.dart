import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:quiz_master/core/ui/widgets/custom_app_bar.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';
import 'package:quiz_master/features/auth/presentation/controllers/auth_controller.dart';
import 'package:quiz_master/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:quiz_master/features/auth/presentation/widgets/sync_status_card.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz_history.dart';
import 'package:quiz_master/features/quiz/presentation/providers/quiz_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final quizzesAsync = ref.watch(quizNotifierProvider);
    final quizNotifier = ref.read(quizNotifierProvider.notifier);
    final historyList = quizNotifier.getQuizHistoryList();
    final isGuest = user == null;

    return Scaffold(
      appBar: customAppBar(
        context: context,
        ref: ref,
        title: 'Profile',
        hasBackButton: true,
      ),
      body: quizzesAsync.when(
        data: (quizzes) {
          final stats = _QuizStats.from(quizzes, historyList);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            children: [
              _ProfileHeaderCard(
                user: user,
                isGuest: isGuest,
                stats: stats,
              ),
              const SizedBox(height: 16),
              if (!isGuest) ...[
                _SyncStatusPanel(
                  stats: stats,
                  onSync: () => _syncQuizzes(context, ref, user),
                ),
                const SizedBox(height: 16),
                _InsightsCard(
                  title: 'Your activity snapshot',
                  subtitle: 'Local and synced progress at a glance.',
                  items: [
                    _InsightItem(
                      icon: Icons.auto_awesome_motion_outlined,
                      label: 'Local quizzes',
                      helper: 'Drafts waiting to sync',
                      value: stats.localOnly.toString(),
                      color: colorScheme.primary,
                    ),
                    _InsightItem(
                      icon: Icons.cloud_done_outlined,
                      label: 'Synced quizzes',
                      helper: 'Backed up to the cloud',
                      value: stats.synced.toString(),
                      color: colorScheme.tertiary,
                    ),
                    _InsightItem(
                      icon: Icons.timeline_outlined,
                      label: 'Quiz attempts',
                      helper: 'Across this device',
                      value: stats.historyCount.toString(),
                      color: colorScheme.secondary,
                    ),
                    _InsightItem(
                      icon: Icons.star_rate_rounded,
                      label: 'Avg. score',
                      helper: stats.historyCount == 0
                          ? 'Play a quiz to get insights'
                          : 'Based on last ${stats.historyCount} sessions',
                      value: stats.averageScore != null
                          ? '${stats.averageScore!.round()}%'
                          : '–',
                      color: colorScheme.outline,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _SignOutButton(
                  onPressed: () => _signOut(context, ref),
                ),
              ] else ...[
                _InsightsCard(
                  title: 'Guest mode insights',
                  subtitle:
                      'Data lives only on this device until you create an account.',
                  items: [
                    _InsightItem(
                      icon: Icons.folder_shared_outlined,
                      label: 'Saved quizzes',
                      helper: 'Stored locally on this device',
                      value: stats.totalQuizzes.toString(),
                      color: colorScheme.primary,
                    ),
                    _InsightItem(
                      icon: Icons.history_rounded,
                      label: 'Attempted quizzes',
                      helper: 'Local quiz sessions',
                      value: stats.historyCount.toString(),
                      color: colorScheme.secondary,
                    ),
                    _InsightItem(
                      icon: Icons.emoji_events_outlined,
                      label: 'Avg. score',
                      helper: stats.historyCount == 0
                          ? 'Play to unlock insights'
                          : 'Across your sessions',
                      value: stats.averageScore != null
                          ? '${stats.averageScore!.round()}%'
                          : '–',
                      color: colorScheme.tertiary,
                    ),
                    _InsightItem(
                      icon: Icons.schedule_rounded,
                      label: 'Last played',
                      helper: 'Most recent quiz',
                      value: stats.lastPlayedAt != null
                          ? DateFormat('MMM d, h:mm a')
                              .format(stats.lastPlayedAt!)
                          : 'Not yet',
                      color: colorScheme.outline,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SyncStatusCard(
                  colorScheme: colorScheme,
                  isSignedIn: false,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SignInScreen(),
                      ),
                    );
                  },
                ),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ProfileErrorState(
          onRetry: () => ref.invalidate(quizNotifierProvider),
        ),
      ),
    );
  }

  Future<void> _syncQuizzes(
      BuildContext context, WidgetRef ref, AppUser user) async {
    await ref.read(quizNotifierProvider.notifier).syncForUser(user.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quizzes synced successfully')),
      );
    }
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    await ref.read(authControllerProvider.notifier).signOut();
    if (context.mounted) {
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }
}

// === BELOW: unchanged or slightly tweaked helper widgets ===

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({
    required this.user,
    required this.isGuest,
    required this.stats,
  });

  final AppUser? user;
  final bool isGuest;
  final _QuizStats stats;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final displayName = isGuest
        ? 'Guest'
        : (user!.displayName?.trim().isEmpty == true
            ? user!.email
            : (user!.displayName ?? user!.email));

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer,
            colorScheme.primary.withValues(alpha: 0.75),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            blurRadius: 24,
            offset: const Offset(0, 18),
            color: colorScheme.primary.withValues(alpha: 0.18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: colorScheme.onPrimary.withValues(alpha: 0.2),
                backgroundImage: (!isGuest && user?.photoUrl != null)
                    ? NetworkImage(user!.photoUrl!)
                    : null,
                child: (isGuest || user?.photoUrl == null)
                    ? Icon(
                        Icons.person_outline_rounded,
                        size: 32,
                        color: colorScheme.onPrimary,
                      )
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: colorScheme.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isGuest ? 'Not signed in' : user!.email,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color:
                                colorScheme.onPrimary.withValues(alpha: 0.85),
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ProfileStatChip(
                  label: 'Quizzes saved',
                  value: stats.totalQuizzes.toString(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ProfileStatChip(
                  label: 'Quizzes played',
                  value: stats.historyCount.toString(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileStatChip extends StatelessWidget {
  const _ProfileStatChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.onPrimary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: colorScheme.onPrimary.withValues(alpha: 0.9),
                ),
          ),
        ],
      ),
    );
  }
}

// _SyncStatusPanel, _StatusInfoChip, _InsightsCard, _InsightItem,
// _SignOutButton, _ProfileErrorState, _QuizStats
// → you can keep exactly as in your last version (or the one you pasted),
// since they already look solid and match the rest of the UI.
class _SyncStatusPanel extends StatelessWidget {
  const _SyncStatusPanel({
    required this.stats,
    required this.onSync,
  });

  final _QuizStats stats;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final lastSyncedText = stats.lastSyncedAt != null
        ? 'Last sync ${DateFormat('MMM d, h:mm a').format(stats.lastSyncedAt!)}'
        : 'Never synced yet';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: colorScheme.primary.withValues(alpha: 0.1),
                    child: Icon(Icons.cloud_sync_outlined,
                        color: colorScheme.primary),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Sync status',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
              FilledButton.tonalIcon(
                onPressed: onSync,
                icon: const Icon(Icons.sync),
                label: const Text('Sync now'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _StatusInfoChip(
                  label: 'Synced',
                  value: stats.synced,
                  color: colorScheme.primary,
                  icon: Icons.check_circle_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatusInfoChip(
                  label: 'Pending',
                  value: stats.pending,
                  color: colorScheme.secondary,
                  icon: Icons.autorenew,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatusInfoChip(
                  label: 'Failed',
                  value: stats.failed,
                  color: colorScheme.error,
                  icon: Icons.error_outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            lastSyncedText,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _StatusInfoChip extends StatelessWidget {
  const _StatusInfoChip({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final int value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                Text(
                  value.toString(),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightsCard extends StatelessWidget {
  const _InsightsCard({
    required this.title,
    required this.subtitle,
    required this.items,
  });

  final String title;
  final String subtitle;
  final List<_InsightItem> items;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 16),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: item.color.withValues(alpha: 0.12),
                    child: Icon(item.icon, color: item.color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.label,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.helper,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    item.value,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: item.color,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightItem {
  const _InsightItem({
    required this.icon,
    required this.label,
    required this.helper,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String helper;
  final String value;
  final Color color;
}

class _SignOutButton extends StatelessWidget {
  const _SignOutButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.logout_rounded),
      label: const Text('Sign out'),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        backgroundColor: colorScheme.errorContainer,
        foregroundColor: colorScheme.onErrorContainer,
        textStyle: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _ProfileErrorState extends StatelessWidget {
  const _ProfileErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 42),
            const SizedBox(height: 12),
            const Text('Unable to load profile data'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizStats {
  const _QuizStats({
    required this.totalQuizzes,
    required this.synced,
    required this.pending,
    required this.failed,
    required this.localOnly,
    required this.historyCount,
    required this.averageScore,
    required this.lastPlayedAt,
    required this.lastSyncedAt,
  });

  final int totalQuizzes;
  final int synced;
  final int pending;
  final int failed;
  final int localOnly;
  final int historyCount;
  final double? averageScore;
  final DateTime? lastPlayedAt;
  final DateTime? lastSyncedAt;

  factory _QuizStats.from(List<Quiz> quizzes, List<QuizHistory> histories) {
    final synced =
        quizzes.where((quiz) => quiz.syncStatus == SyncStatus.synced).length;
    final pending =
        quizzes.where((quiz) => quiz.syncStatus == SyncStatus.pending).length;
    final failed =
        quizzes.where((quiz) => quiz.syncStatus == SyncStatus.failed).length;
    final localOnly = quizzes.where((quiz) => quiz.userId == null).length;

    DateTime? lastSyncedAt;
    for (final quiz in quizzes) {
      final candidate = quiz.lastSyncedAt;
      if (candidate == null) continue;
      if (lastSyncedAt == null || candidate.isAfter(lastSyncedAt)) {
        lastSyncedAt = candidate;
      }
    }

    DateTime? lastPlayedAt;
    double scoreAccumulator = 0;
    for (final history in histories) {
      if (lastPlayedAt == null || history.playedAt.isAfter(lastPlayedAt)) {
        lastPlayedAt = history.playedAt;
      }
      scoreAccumulator += history.scorePercent;
    }
    final averageScore =
        histories.isEmpty ? null : scoreAccumulator / histories.length;

    return _QuizStats(
      totalQuizzes: quizzes.length,
      synced: synced,
      pending: pending,
      failed: failed,
      localOnly: localOnly,
      historyCount: histories.length,
      averageScore: averageScore,
      lastPlayedAt: lastPlayedAt,
      lastSyncedAt: lastSyncedAt,
    );
  }
}
