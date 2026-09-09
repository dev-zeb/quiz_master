import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:quiz_master/core/theme/mode/theme_bloc.dart';
import 'package:quiz_master/core/theme/theme_prefs.dart';
import 'package:quiz_master/core/constants/storage_keys.dart';
import 'package:quiz_master/features/auth/data/datasources/firebase_auth_data_source.dart';
import 'package:quiz_master/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:quiz_master/features/auth/domain/repositories/auth_repository.dart';
import 'package:quiz_master/features/auth/domain/usecases/get_auth_state_changes.dart';
import 'package:quiz_master/features/auth/domain/usecases/get_current_user.dart';
import 'package:quiz_master/features/auth/domain/usecases/reload_current_user.dart';
import 'package:quiz_master/features/auth/domain/usecases/send_email_verification.dart';
import 'package:quiz_master/features/auth/domain/usecases/send_password_reset_email.dart';
import 'package:quiz_master/features/auth/domain/usecases/sign_in.dart';
import 'package:quiz_master/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:quiz_master/features/auth/domain/usecases/sign_out.dart';
import 'package:quiz_master/features/auth/domain/usecases/sign_up.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:quiz_master/features/auth/presentation/forgot_password/cubit/password_reset_cubit.dart';
import 'package:quiz_master/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';
import 'package:quiz_master/features/auth/presentation/sign_out/cubit/sign_out_cubit.dart';
import 'package:quiz_master/features/auth/presentation/sign_up/cubit/sign_up_cubit.dart';
import 'package:quiz_master/features/auth/presentation/verify_email/cubit/email_verification_cubit.dart';
import 'package:quiz_master/features/quiz/data/datasources/local/quiz_local_data_source.dart';
import 'package:quiz_master/features/quiz/data/datasources/remote/ai_quiz_remote_data_source.dart';
import 'package:quiz_master/features/quiz/data/datasources/remote/quiz_remote_data_source.dart';
import 'package:quiz_master/features/quiz/data/models/quiz_history_model.dart';
import 'package:quiz_master/features/quiz/data/models/quiz_model.dart';
import 'package:quiz_master/features/quiz/data/repositories/ai_quiz_repository_impl.dart';
import 'package:quiz_master/features/quiz/data/repositories/quiz_repository_impl.dart';
import 'package:quiz_master/features/quiz/domain/repositories/ai_quiz_repository.dart';
import 'package:quiz_master/features/quiz/domain/repositories/quiz_repository.dart';
import 'package:quiz_master/features/quiz/presentation/bloc/ai_quiz_bloc.dart';
import 'package:quiz_master/features/quiz/presentation/bloc/quiz_bloc.dart';
import 'package:quiz_master/features/topic/data/datasources/topic_definition_data_source.dart';
import 'package:quiz_master/features/topic/data/datasources/topic_progress_local_data_source.dart';
import 'package:quiz_master/features/topic/data/models/chapter_status_model.dart';
import 'package:quiz_master/features/topic/data/repositories/topic_repository_impl.dart';
import 'package:quiz_master/features/topic/domain/repositories/topic_repository.dart';
import 'package:quiz_master/features/topic/presentation/bloc/topic_bloc.dart';

final GetIt getIt = GetIt.instance;

Future<void> configureDependencies() async {
  if (getIt.isRegistered<ThemePrefs>()) {
    return;
  }

  _registerCoreDependencies();
  _registerAuthDependencies();
  _registerQuizDependencies();
  _registerTopicDependencies();
}

void _registerCoreDependencies() {
  getIt.registerLazySingleton<ThemePrefs>(ThemePrefs.new);

  getIt.registerFactory<ThemeBloc>(() => ThemeBloc(getIt<ThemePrefs>()));

  getIt.registerLazySingleton<http.Client>(
    http.Client.new,
    dispose: (client) => client.close(),
  );

  getIt.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );
}

void _registerAuthDependencies() {
  getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  getIt.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn.instance);

  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => FirebaseAuthRemoteDataSource(
      getIt<FirebaseAuth>(),
      getIt<GoogleSignIn>(),
    ),
  );

  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(getIt<AuthRemoteDataSource>()),
  );

  getIt.registerLazySingleton(
    () => GetAuthStateChanges(getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton(() => GetCurrentUser(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => SignIn(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => SignInWithGoogle(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => SignUp(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => SignOut(getIt<AuthRepository>()));
  getIt.registerLazySingleton(
    () => SendPasswordResetEmail(getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton(
    () => SendEmailVerification(getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton(() => ReloadCurrentUser(getIt<AuthRepository>()));

  getIt.registerFactory(() => AuthBloc(getIt<GetAuthStateChanges>()));
  getIt.registerFactory(
    () => SignInCubit(getIt<SignIn>(), getIt<SignInWithGoogle>()),
  );
  getIt.registerFactory(() => SignUpCubit(getIt<SignUp>()));
  getIt.registerFactory(
    () => PasswordResetCubit(getIt<SendPasswordResetEmail>()),
  );
  getIt.registerFactory(
    () => EmailVerificationCubit(
      getIt<SendEmailVerification>(),
      getIt<ReloadCurrentUser>(),
    ),
  );
  getIt.registerFactory(() => SignOutCubit(getIt<SignOut>()));
}

void _registerQuizDependencies() {
  getIt.registerLazySingleton<AiQuizRemoteDataSource>(
    () => AiQuizRemoteDataSource(getIt<http.Client>()),
  );

  getIt.registerLazySingleton<QuizRemoteDataSource>(
    () => FirestoreQuizRemoteDataSource(getIt<FirebaseFirestore>()),
  );

  final quizBox = Hive.box<QuizModel>(StorageKeys.quizBoxName);

  final quizHistoryBox = Hive.box<QuizHistoryModel>(
    StorageKeys.quizHistoryBoxName,
  );

  getIt.registerLazySingleton<QuizLocalDataSource>(
    () => HiveLocalDataSource(quizBox: quizBox, quizHistoryBox: quizHistoryBox),
  );

  getIt.registerLazySingleton<AiQuizRepository>(
    () => AiQuizRepositoryImpl(getIt<AiQuizRemoteDataSource>()),
  );

  getIt.registerLazySingleton<QuizRepository>(
    () => QuizRepositoryImpl(
      getIt<QuizLocalDataSource>(),
      getIt<QuizRemoteDataSource>(),
    ),
  );

  getIt.registerFactory<QuizBloc>(
    () => QuizBloc(
      quizRepository: getIt<QuizRepository>(),
      authRepository: getIt<AuthRepository>(),
    ),
  );

  getIt.registerFactory<AiQuizBloc>(
    () => AiQuizBloc(getIt<AiQuizRepository>()),
  );
}

void _registerTopicDependencies() {
  final chapterStatusBox = Hive.box<ChapterStatusModel>(
    StorageKeys.chapterStatusBoxName,
  );

  getIt.registerLazySingleton<TopicDefinitionDataSource>(
    SampleTopicDefinitionDataSource.new,
  );

  getIt.registerLazySingleton<TopicProgressLocalDataSource>(
    () => HiveTopicProgressLocalDataSource(statusBox: chapterStatusBox),
  );

  getIt.registerLazySingleton<TopicRepository>(
    () => TopicRepositoryImpl(
      definitionDataSource: getIt<TopicDefinitionDataSource>(),
      progressLocalDataSource: getIt<TopicProgressLocalDataSource>(),
    ),
  );

  getIt.registerFactory<TopicBloc>(
    () => TopicBloc(topicRepository: getIt<TopicRepository>()),
  );
}

Future<void> resetDependenciesForTesting() async {
  await getIt.reset();
}
