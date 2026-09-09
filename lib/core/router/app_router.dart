import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz_master/core/constants/route_paths.dart';
import 'package:quiz_master/core/router/route_error_screen.dart';
import 'package:quiz_master/core/ui/screens/home_dashboard_screen.dart';
import 'package:quiz_master/core/ui/screens/home_shell_screen.dart';
import 'package:quiz_master/core/ui/screens/settings_page.dart';
import 'package:quiz_master/core/ui/screens/start_screen.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_state.dart';
import 'package:quiz_master/features/auth/presentation/screens/profile_screen.dart';
import 'package:quiz_master/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:quiz_master/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:quiz_master/features/auth/presentation/forgot_password/cubit/password_reset_cubit.dart';
import 'package:quiz_master/features/auth/presentation/forgot_password/screen/forgot_password_screen.dart';
import 'package:quiz_master/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';
import 'package:quiz_master/features/auth/presentation/sign_out/cubit/sign_out_cubit.dart';
import 'package:quiz_master/features/auth/presentation/sign_up/cubit/sign_up_cubit.dart';
import 'package:quiz_master/features/auth/presentation/verify_email/cubit/email_verification_cubit.dart';
import 'package:quiz_master/features/auth/presentation/verify_email/screen/verify_email_screen.dart';
import 'package:quiz_master/core/di/injection.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz.dart';
import 'package:quiz_master/features/quiz/domain/entities/quiz_history.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_editor_screen.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_generate_screen.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_history_detail.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_history_screen.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_list_screen.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_play_screen.dart';
import 'package:quiz_master/features/quiz/presentation/screens/quiz_result_screen.dart';
import 'package:quiz_master/features/topic/presentation/screens/chapter_content_screen.dart';
import 'package:quiz_master/features/topic/presentation/screens/topic_list_screen.dart';
import 'package:quiz_master/features/topic/presentation/screens/topic_screen.dart';

import 'go_router_refresh_stream.dart';

export 'package:quiz_master/core/constants/route_paths.dart';

GoRouter createAppRouter(AuthBloc authBloc) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'rootNavigator',
  );

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.home,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    debugLogDiagnostics: false,
    errorBuilder: (context, state) {
      return RouteErrorScreen(
        title: 'Navigation error',
        message:
            state.error?.toString() ??
            'The requested page could not be opened.',
        error: state.error,
      );
    },
    redirect: (context, state) {
      final isSignedIn = authBloc.state is AuthAuthenticated;
      final location = state.matchedLocation;

      final isAuthRoute =
          location == AppRoutes.signIn ||
          location == AppRoutes.signUp ||
          location == AppRoutes.forgotPassword;

      // Profile intentionally remains available to guests. Later, genuinely
      // protected operations can redirect independently without removing the
      // bottom-navigation shell.
      if (isSignedIn && isAuthRoute) {
        return AppRoutes.redirectDestination(state.uri) ?? AppRoutes.home;
      }

      return null;
    },
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return HomeShellScreen(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) {
                  return const HomeDashboardScreen();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.quizzes,
                builder: (context, state) {
                  return const QuizListScreen();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) {
                  return const SettingsScreen();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) {
                  return BlocProvider(
                    create: (_) => getIt<SignOutCubit>(),
                    child: const ProfileScreen(),
                  );
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.legacyHome,
        builder: (context, state) {
          return const StartScreen();
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.signIn,
        builder: (context, state) {
          return BlocProvider(
            create: (_) => getIt<SignInCubit>(),
            child: const SignInScreen(),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.signUp,
        builder: (context, state) {
          return BlocProvider(
            create: (_) => getIt<SignUpCubit>(),
            child: const SignUpScreen(),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.forgotPassword,
        builder: (context, state) {
          return BlocProvider(
            create: (_) => getIt<PasswordResetCubit>(),
            child: const ForgotPasswordScreen(),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.verifyEmail,
        builder: (context, state) {
          return BlocProvider(
            create: (_) => getIt<EmailVerificationCubit>(),
            child: const VerifyEmailScreen(),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.quizHistory,
        builder: (context, state) {
          return const QuizHistoryScreen();
        },
        routes: <RouteBase>[
          GoRoute(
            path: 'detail',
            builder: (context, state) {
              final history = state.extra;

              if (history is! QuizHistory) {
                return const RouteErrorScreen(
                  message: 'Quiz history information was not provided.',
                );
              }

              return QuizHistoryDetail(quizHistory: history);
            },
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.quizGenerate,
        builder: (context, state) {
          return const QuizGenerateScreen();
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.quizEditor,
        builder: (context, state) {
          final quiz = state.extra;

          return QuizEditorScreen(quiz: quiz is Quiz ? quiz : null);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.quizPlay,
        builder: (context, state) {
          final quiz = state.extra;

          if (quiz is! Quiz) {
            return const RouteErrorScreen(
              message: 'The selected quiz could not be loaded.',
            );
          }

          return QuizPlayScreen(quiz: quiz);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.quizResult,
        builder: (context, state) {
          final history = state.extra;

          if (history is! QuizHistory) {
            return const RouteErrorScreen(
              message: 'The quiz result information is unavailable.',
            );
          }

          return QuizResultScreen(quizHistory: history);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.topics,
        builder: (context, state) {
          return const TopicListScreen();
        },
        routes: <RouteBase>[
          GoRoute(
            path: ':topicId',
            builder: (context, state) {
              final topicId = state.pathParameters['topicId']?.trim();

              if (topicId == null || topicId.isEmpty) {
                return const RouteErrorScreen(
                  message: 'A valid topic identifier was not provided.',
                );
              }

              return TopicScreen(topicId: topicId);
            },
            routes: <RouteBase>[
              GoRoute(
                path: 'chapters/:chapterId',
                builder: (context, state) {
                  final topicId = state.pathParameters['topicId']?.trim();

                  final chapterId = state.pathParameters['chapterId']?.trim();

                  if (topicId == null ||
                      topicId.isEmpty ||
                      chapterId == null ||
                      chapterId.isEmpty) {
                    return const RouteErrorScreen(
                      message: 'The requested chapter could not be identified.',
                    );
                  }

                  return ChapterContentScreen(
                    topicId: topicId,
                    chapterId: chapterId,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
