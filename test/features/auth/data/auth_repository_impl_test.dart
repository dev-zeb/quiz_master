import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/core/error/app_failure.dart';
import 'package:quiz_master/core/error/result.dart';
import 'package:quiz_master/features/auth/data/datasources/firebase_auth_data_source.dart';
import 'package:quiz_master/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';

void main() {
  late FakeAuthRemoteDataSource dataSource;
  late AuthRepositoryImpl repository;

  setUp(() {
    dataSource = FakeAuthRemoteDataSource();
    repository = AuthRepositoryImpl(dataSource);
  });

  tearDown(() async => dataSource.dispose());

  test('maps Firebase user identity to AppUser', () async {
    final firebaseUser = FakeFirebaseUser(
      uidValue: 'u1',
      emailValue: 'person@example.com',
      displayNameValue: 'Person',
      photoUrlValue: 'https://example.com/avatar.png',
      verifiedValue: true,
    );
    dataSource.user = firebaseUser;

    expect(repository.currentUser?.id, 'u1');
    expect(repository.currentUser?.isEmailVerified, isTrue);

    final expectation = expectLater(
      repository.authStateChanges,
      emits(predicate<AppUser?>((user) => user?.displayName == 'Person')),
    );
    dataSource.controller.add(firebaseUser);
    await expectation;
  });

  test('maps null auth state to null', () async {
    final expectation = expectLater(repository.authStateChanges, emits(isNull));
    dataSource.controller.add(null);
    await expectation;
  });

  test(
    'maps Firebase sign-in failures to provider-independent failure',
    () async {
      dataSource.signInError = FirebaseAuthException(
        code: 'invalid-credential',
      );
      final result = await repository.signIn(
        email: 'person@example.com',
        password: 'wrong-password',
      );
      final failure = result.failureOrNull;
      expect(failure, isA<AuthenticationFailure>());
      expect(
        (failure! as AuthenticationFailure).reason,
        AuthenticationFailureType.invalidCredentials,
      );
    },
  );

  test('trims email before password reset delegation', () async {
    final result = await repository.sendPasswordResetEmail(
      email: ' person@example.com ',
    );
    expect(result, isA<Success<void>>());
    expect(dataSource.resetEmail, 'person@example.com');
  });
}

final class FakeFirebaseUser implements User {
  FakeFirebaseUser({
    required this.uidValue,
    required this.emailValue,
    required this.displayNameValue,
    required this.photoUrlValue,
    required this.verifiedValue,
  });

  final String uidValue;
  final String? emailValue;
  final String? displayNameValue;
  final String? photoUrlValue;
  final bool verifiedValue;

  @override
  String get uid => uidValue;
  @override
  String? get email => emailValue;
  @override
  String? get displayName => displayNameValue;
  @override
  String? get photoURL => photoUrlValue;
  @override
  bool get emailVerified => verifiedValue;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class FakeAuthRemoteDataSource implements AuthRemoteDataSource {
  final StreamController<User?> controller =
      StreamController<User?>.broadcast();
  User? user;
  Object? signInError;
  String? resetEmail;

  @override
  Stream<User?> get authStateChanges => controller.stream;
  @override
  User? get currentUser => user;
  @override
  Future<void> initialize() async {}
  @override
  Future<User> signIn({required String email, required String password}) async {
    if (signInError case final error?) throw error;
    return user!;
  }

  @override
  Future<User> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async => user!;
  @override
  Future<User> signInWithGoogle() async => user!;
  @override
  Future<void> signOut() async {}
  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    resetEmail = email;
  }

  @override
  Future<void> sendEmailVerification() async {}
  @override
  Future<void> reloadCurrentUser() async {}
  Future<void> dispose() => controller.close();
}
