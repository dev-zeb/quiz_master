import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/core/error/app_failure.dart';
import 'package:quiz_master/core/error/result.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';
import 'package:quiz_master/features/auth/domain/usecases/sign_in.dart';
import 'package:quiz_master/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:quiz_master/features/auth/domain/usecases/sign_up.dart';
import 'package:quiz_master/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';
import 'package:quiz_master/features/auth/presentation/sign_in/cubit/sign_in_state.dart';
import 'package:quiz_master/features/auth/presentation/sign_up/cubit/sign_up_cubit.dart';
import 'package:quiz_master/features/auth/presentation/sign_up/cubit/sign_up_state.dart';

import '../helpers/fake_auth_repository.dart';

void main() {
  const user = AppUser(id: 'u1', email: 'person@example.com');
  late FakeAuthRepository repository;

  setUp(() {
    repository = FakeAuthRepository()
      ..signInResult = const Success<AppUser>(user)
      ..signUpResult = const Success<AppUser>(user)
      ..googleResult = const Success<AppUser>(user);
  });

  tearDown(() async => repository.dispose());

  test('SignInCubit emits submitting then success', () async {
    final cubit = SignInCubit(SignIn(repository), SignInWithGoogle(repository));
    final expectation = expectLater(
      cubit.stream,
      emitsInOrder(<SignInState>[
        const SignInSubmitting(),
        const SignInSuccess(),
      ]),
    );
    await cubit.withEmail(email: user.email, password: 'secret12');
    await expectation;
    await cubit.close();
  });

  test('SignInCubit exposes friendly failure', () async {
    repository.signInResult = const FailureResult<AppUser>(
      AuthenticationFailure(message: 'Incorrect email or password.'),
    );
    final cubit = SignInCubit(SignIn(repository), SignInWithGoogle(repository));
    final expectation = expectLater(
      cubit.stream,
      emitsInOrder(<Matcher>[isA<SignInSubmitting>(), isA<SignInFailure>()]),
    );
    await cubit.withEmail(email: user.email, password: 'wrong');
    await expectation;
    await cubit.close();
  });

  test('SignUpCubit emits submitting then success', () async {
    final cubit = SignUpCubit(SignUp(repository));
    final expectation = expectLater(
      cubit.stream,
      emitsInOrder(<SignUpState>[
        const SignUpSubmitting(),
        const SignUpSuccess(),
      ]),
    );
    await cubit.submit(email: user.email, password: 'secret12');
    await expectation;
    await cubit.close();
  });
}
