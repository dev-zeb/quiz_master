import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../features/auth/domain/entities/app_user.dart';
import '../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../../features/auth/presentation/bloc/auth_state.dart';
import '../widgets/circular_border_button.dart';
import '../widgets/gradient_quiz_button.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            SizedBox(
              height: double.infinity,
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/quiz_master_icon.png',
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.85),
                    width: 180,
                  ),
                  const SizedBox(height: 20),
                  CircularBorderedButton(
                    text: 'Play Quiz',
                    icon: Icons.play_arrow,
                    isRightAligned: false,
                    onTap: () => context.push('/quizzes'),
                  ),
                  const SizedBox(height: 12),
                  CircularBorderedButton(
                    text: 'History',
                    icon: Icons.history,
                    isRightAligned: false,
                    onTap: () => context.push('/history'),
                  ),
                  const SizedBox(height: 12),
                  CircularBorderedButton(
                    text: 'Settings',
                    icon: Icons.settings,
                    isRightAligned: false,
                    onTap: () => context.push('/settings'),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 32,
              right: 20,
              child: _HomeAccountButton(user: user),
            ),
            Positioned(
              bottom: 56,
              left: 28,
              child: GradientQuizButton(
                onTap: () => context.push('/generate'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeAccountButton extends StatelessWidget {
  const _HomeAccountButton({required this.user});

  final AppUser? user;

  bool get _isGuest => user == null;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(999),
      elevation: 1,
      child: InkWell(
        onTap: () =>
            _isGuest ? context.push('/sign-in') : context.push('/profile'),
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _AccountAvatar(user: user),
              const SizedBox(width: 10),
              Text(
                _isGuest ? 'Login / Signup' : 'Profile',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountAvatar extends StatelessWidget {
  const _AccountAvatar({required this.user});

  final AppUser? user;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (user == null) {
      return CircleAvatar(
        radius: 16,
        backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
        child: Icon(
          Icons.login_rounded,
          color: colorScheme.primary,
          size: 18,
        ),
      );
    }

    final displayName = user!.displayName?.trim();
    final fallback = user!.email.trim();
    final source =
        displayName != null && displayName.isNotEmpty ? displayName : fallback;

    return CircleAvatar(
      radius: 16,
      backgroundColor: colorScheme.primary,
      child: Text(
        _initials(source),
        style: TextStyle(
          color: colorScheme.onPrimary,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  String _initials(String value) {
    final parts = value
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList(growable: false);

    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();

    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }
}
