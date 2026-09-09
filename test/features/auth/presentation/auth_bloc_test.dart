import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';
import 'package:quiz_master/features/auth/domain/usecases/get_auth_state_changes.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_event.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_state.dart';

import '../helpers/fake_auth_repository.dart';

void main() {
  const user = AppUser(id: 'u1', email: 'person@example.com');
  late FakeAuthRepository repository;
  late AuthBloc bloc;

  setUp(() {
    repository = FakeAuthRepository();
    bloc = AuthBloc(GetAuthStateChanges(repository));
  });

  tearDown(() async {
    await bloc.close();
    await repository.dispose();
  });

  test('starts unknown and follows null/user/null session changes', () async {
    expect(bloc.state, const AuthInitial());
    final expectation = expectLater(
      bloc.stream,
      emitsInOrder(<AuthState>[
        const AuthUnauthenticated(),
        const AuthAuthenticated(user),
        const AuthUnauthenticated(),
      ]),
    );
    bloc.add(const AuthStarted());
    await Future<void>.delayed(Duration.zero);
    repository.authController
      ..add(null)
      ..add(user)
      ..add(null);
    await expectation;
  });

  test('cancels the auth subscription when closed', () async {
    bloc.add(const AuthStarted());
    await Future<void>.delayed(Duration.zero);
    expect(repository.authController.hasListener, isTrue);
    await bloc.close();
    expect(repository.authController.hasListener, isFalse);
  });
}
