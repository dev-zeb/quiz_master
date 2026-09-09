import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz_master/core/config/hive_init.dart';
import 'package:quiz_master/core/theme/app_themes.dart';
import 'package:quiz_master/core/constants/app_ui_strings.dart';
import 'package:quiz_master/core/di/injection.dart';
import 'package:quiz_master/core/error/app_error_handler.dart';
import 'package:quiz_master/core/firebase/firebase_initializer.dart';
import 'package:quiz_master/core/router/app_router.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_event.dart';
import 'package:quiz_master/features/quiz/presentation/bloc/quiz_bloc.dart';
import 'package:quiz_master/features/quiz/presentation/bloc/quiz_event.dart';
import 'package:quiz_master/features/topic/presentation/bloc/topic_bloc.dart';
import 'package:quiz_master/features/topic/presentation/bloc/topic_event.dart';

import 'core/theme/mode/theme_bloc.dart';
import 'core/theme/mode/theme_event.dart';
import 'core/theme/mode/theme_state.dart';

Future<void> main() async {
  await runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();

    FlutterError.onError = AppErrorHandler.handleFlutterError;
    PlatformDispatcher.instance.onError = AppErrorHandler.handlePlatformError;

    await dotenv.load(fileName: '.env');

    await initializeHive();
    await initializeFirebase();
    await configureDependencies();

    runApp(const QuizMasterApp());
  }, AppErrorHandler.handleZoneError);
}

class QuizMasterApp extends StatefulWidget {
  const QuizMasterApp({super.key});

  @override
  State<QuizMasterApp> createState() {
    return _QuizMasterAppState();
  }
}

class _QuizMasterAppState extends State<QuizMasterApp> {
  late final AuthBloc _authBloc;
  late final ThemeBloc _themeBloc;
  late final QuizBloc _quizBloc;
  late final TopicBloc _topicBloc;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();

    _authBloc = getIt<AuthBloc>()..add(const AuthStarted());

    _themeBloc = getIt<ThemeBloc>()..add(const ThemeBootstrapped());

    _quizBloc = getIt<QuizBloc>()..add(QuizBootstrapped());

    _topicBloc = getIt<TopicBloc>()..add(TopicBootstrapped());

    _router = createAppRouter(_authBloc);
  }

  @override
  void dispose() {
    _router.dispose();

    unawaited(_authBloc.close());
    unawaited(_themeBloc.close());
    unawaited(_quizBloc.close());
    unawaited(_topicBloc.close());

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<ThemeBloc>.value(value: _themeBloc),
        BlocProvider<QuizBloc>.value(value: _quizBloc),
        BlocProvider<TopicBloc>.value(value: _topicBloc),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        buildWhen: (previous, current) {
          return previous.theme != current.theme;
        },
        builder: (context, themeState) {
          return MaterialApp.router(
            title: AppUiStrings.appName,
            debugShowCheckedModeBanner: false,
            theme: AppThemes.lightTheme,
            darkTheme: AppThemes.darkTheme,
            themeMode: themeState.themeMode,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
