import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/core/error/result.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';
import 'package:quiz_master/features/auth/domain/usecases/get_auth_state_changes.dart';
import 'package:quiz_master/features/auth/domain/usecases/get_current_user.dart';
import 'package:quiz_master/features/auth/domain/usecases/reload_current_user.dart';
import 'package:quiz_master/features/auth/domain/usecases/send_email_verification.dart';
import 'package:quiz_master/features/auth/domain/usecases/send_password_reset_email.dart';
import 'package:quiz_master/features/auth/domain/usecases/sign_in.dart';
import 'package:quiz_master/features/auth/domain/usecases/sign_out.dart';
import 'package:quiz_master/features/auth/domain/usecases/sign_up.dart';

import '../helpers/fake_auth_repository.dart';

void main() {
  const user = AppUser(id: 'u1', email: 'person@example.com');
  late FakeAuthRepository repository;

  setUp(() {
    repository = FakeAuthRepository()
      ..current = user
      ..signInResult = const Success<AppUser>(user)
      ..signUpResult = const Success<AppUser>(user);
  });

  tearDown(() async => repository.dispose());

  test('GetCurrentUser delegates to the repository', () {
    expect(GetCurrentUser(repository)(), user);
  });

  test('GetAuthStateChanges exposes the repository stream', () async {
    final expectation = expectLater(
      GetAuthStateChanges(repository)(),
      emits(user),
    );
    repository.authController.add(user);
    await expectation;
  });

  test('SignIn delegates credentials', () async {
    final result = await SignIn(repository)(
      email: user.email,
      password: 'secret12',
    );
    expect(result, isA<Success<AppUser>>());
    expect(repository.signInCalls, 1);
    expect(repository.lastEmail, user.email);
    expect(repository.lastPassword, 'secret12');
  });

  test('SignUp delegates identity fields', () async {
    await SignUp(repository)(
      email: user.email,
      password: 'secret12',
      displayName: 'Person',
    );
    expect(repository.signUpCalls, 1);
    expect(repository.lastDisplayName, 'Person');
  });

  test('account operation use cases delegate once', () async {
    await SignOut(repository)();
    await SendPasswordResetEmail(repository)(email: user.email);
    await SendEmailVerification(repository)();
    await ReloadCurrentUser(repository)();
    expect(repository.signOutCalls, 1);
    expect(repository.resetCalls, 1);
    expect(repository.verificationCalls, 1);
    expect(repository.reloadCalls, 1);
  });
}
