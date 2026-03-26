import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz_master/core/ui/screens/about_quiz_master_screen.dart';
import 'package:quiz_master/core/ui/screens/settings_page.dart';
import 'package:quiz_master/core/ui/screens/start_screen.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_state.dart';
import 'package:quiz_master/features/auth/presentation/screens/profile_screen.dart';
import 'package:quiz_master/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:quiz_master/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz_history.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_editor_screen.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_generate_screen.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_history_detail.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_history_screen.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_history_sessions_screen.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_list_screen.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_play_screen.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_result_screen.dart';
import 'package:quiz_master/features/quiz/presentation/view_models/quiz_history_summary.dart';

import 'go_router_refresh_stream.dart';

GoRouter createAppRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final authState = authBloc.state;
      final isAuthBootstrapping =
          authState is AuthInitial || authState is AuthLoading;

      if (isAuthBootstrapping) return null;

      final isSignedIn = authState is AuthAuthenticated;
      final isAuthRoute = state.matchedLocation == '/sign-in' ||
          state.matchedLocation == '/sign-up';

      final protected = <String>{'/profile'};

      final isProtected = protected.contains(state.matchedLocation);

      if (!isSignedIn && isProtected && !isAuthRoute) return '/sign-in';
      if (isSignedIn && isAuthRoute) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => const StartScreen(),
        routes: [
          GoRoute(
            path: 'settings',
            builder: (context, _) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: 'about',
                builder: (context, _) => const AboutQuizMasterScreen(),
              ),
            ],
          ),
          GoRoute(
            path: 'profile',
            builder: (context, _) => const ProfileScreen(),
          ),
          GoRoute(
            path: 'sign-in',
            builder: (context, _) => const SignInScreen(),
          ),
          GoRoute(
            path: 'sign-up',
            builder: (context, _) => const SignUpScreen(),
          ),
          GoRoute(
            path: 'quizzes',
            builder: (context, _) => const QuizListScreen(),
          ),
          GoRoute(
            path: 'history',
            builder: (context, _) => const QuizHistoryScreen(),
          ),
          GoRoute(
            path: 'history/detail',
            builder: (context, state) {
              final history = state.extra;
              if (history is! QuizHistory) {
                return const _RouteDataErrorScreen(
                  message: 'The selected quiz history could not be loaded.',
                );
              }
              return QuizHistoryDetail(quizHistory: history);
            },
          ),
          GoRoute(
            path: 'history/quiz',
            builder: (context, state) {
              final summary = state.extra;
              if (summary is! QuizHistorySummary) {
                return const _RouteDataErrorScreen(
                  message:
                      'The selected quiz history overview could not be loaded.',
                );
              }
              return QuizHistorySessionsScreen(summary: summary);
            },
          ),
          GoRoute(
            path: 'generate',
            builder: (context, _) => const QuizGenerateScreen(),
          ),
          GoRoute(
            path: 'editor',
            builder: (context, state) {
              final extra = state.extra;
              if (extra != null && extra is! Quiz) {
                return const _RouteDataErrorScreen(
                  message:
                      'The requested quiz could not be opened in the editor.',
                );
              }
              return QuizEditorScreen(quiz: extra as Quiz?);
            },
          ),
          GoRoute(
            path: 'play',
            builder: (context, state) {
              final quiz = state.extra;
              if (quiz is! Quiz) {
                return const _RouteDataErrorScreen(
                  message: 'The selected quiz could not be loaded.',
                );
              }
              return QuizPlayScreen(quiz: quiz);
            },
          ),
          GoRoute(
            path: 'result',
            builder: (context, state) {
              final history = state.extra;
              if (history is! QuizHistory) {
                return const _RouteDataErrorScreen(
                  message: 'This quiz result is no longer available.',
                );
              }
              return QuizResultScreen(quizHistory: history);
            },
          ),
        ],
      ),
    ],
  );
}

class _RouteDataErrorScreen extends StatelessWidget {
  const _RouteDataErrorScreen({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Navigation issue')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 44,
                color: colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(color: colorScheme.primary, fontSize: 16),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/'),
                child: const Text('Go home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
