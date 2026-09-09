import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz_master/core/theme/app_radius.dart';
import 'package:quiz_master/core/theme/app_spacing.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';
import 'package:quiz_master/core/constants/app_ui_strings.dart';
import 'package:quiz_master/core/router/app_router.dart';
import 'package:quiz_master/core/ui/widgets/app_backgrounds.dart';
import 'package:quiz_master/core/ui/widgets/custom_app_bar.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_state.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final effectiveUser =
        user ??
        const AppUser(
          id: 'guest-local',
          email: '',
          displayName: 'Guest',
          photoUrl: null,
        );
    final displayName = effectiveUser.displayName?.trim().isNotEmpty == true
        ? effectiveUser.displayName!
        : (effectiveUser.email.isNotEmpty ? effectiveUser.email : 'Guest');

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: customAppBar(
        context: context,
        title: AppUiStrings.appName,
        hasBackButton: false,
        actionButtons: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: context.colors.secondary,
              child: Text(
                displayName.substring(0, 1).toUpperCase(),
                style: TextStyle(
                  color: context.colors.onSecondary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
      body: AppHubBackground(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Text(
                'Welcome back, $displayName',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: context.appColors.onDecorative,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Choose a path, practise with quizzes, and keep moving.',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.appColors.onDecorativeMuted,
                ),
              ),
              const SizedBox(height: 18),
              _HomeFeatureCard(
                title: 'Learning Paths',
                description:
                    'Explore skill trees for Flutter, backend, databases, and more.',
                icon: Icons.route_rounded,
                colors: <Color>[
                  context.appColors.homeGradientStart,
                  context.appColors.homeGradientEnd,
                ],
                onTap: () => context.push(AppRoutes.topics),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _CompactHomeAction(
                      title: 'Create Quiz',
                      icon: Icons.auto_awesome_rounded,
                      color: context.appColors.warning,
                      onTap: () => context.push(AppRoutes.quizGenerate),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _CompactHomeAction(
                      title: 'History',
                      icon: Icons.history_rounded,
                      color: context.colors.secondary,
                      onTap: () => context.push(AppRoutes.quizHistory),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Today’s focus',
                style: context.textTheme.titleMedium?.copyWith(
                  color: context.appColors.onDecorative,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              const _TodayFocusCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeFeatureCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  const _HomeFeatureCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.surface.withValues(alpha: 0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: context.appColors.decorativeBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: context.appColors.decorativeSurface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Icon(
                  icon,
                  color: context.appColors.onDecorative,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.textTheme.titleLarge?.copyWith(
                        color: context.appColors.onDecorative,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.appColors.onDecorativeMuted,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                color: context.appColors.onDecorative,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactHomeAction extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CompactHomeAction({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.surface.withValues(alpha: 0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.appColors.surfaceRaised,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: color.withValues(alpha: 0.24)),
          ),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: context.textTheme.labelLarge?.copyWith(
                    color: context.colors.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayFocusCard extends StatelessWidget {
  const _TodayFocusCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: context.colors.outline),
      ),
      child: Row(
        children: [
          Icon(
            Icons.lightbulb_rounded,
            color: context.appColors.warning,
            size: 30,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Complete one chapter and reinforce it with a short quiz.',
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colors.onSurface.withValues(alpha: 0.72),
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
