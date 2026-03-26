import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_master/features/auth/domain/usecases/auth_use_cases.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_event.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_state.dart';

import '../../../../helpers/fake_repositories.dart';

void main() {
  group('AuthBloc', () {
    late FakeAuthRepository authRepository;
    late AuthBloc bloc;

    setUp(() {
      authRepository = FakeAuthRepository();
      bloc = AuthBloc(AuthUseCases(authRepository));
    });

    tearDown(() async {
      await bloc.close();
      await authRepository.dispose();
    });

    test(
      'emits loading then authenticated when auth stream restores a user',
      () async {
        final statesFuture = bloc.stream.take(2).toList();

        bloc.add(AuthStarted());
        await Future<void>.delayed(Duration.zero);
        authRepository.emitAuthState(sampleUser());

        final states = await statesFuture;

        expect(states.first, isA<AuthLoading>());
        expect(states.last, isA<AuthAuthenticated>());
        expect((states.last as AuthAuthenticated).user.id, 'user-1');
      },
    );

    test('emits loading then unauthenticated when sign out succeeds', () async {
      authRepository.seedCurrentUser(sampleUser());
      final statesFuture = bloc.stream.take(2).toList();

      bloc.add(AuthSignOutRequested());

      final states = await statesFuture;

      expect(states.first, isA<AuthLoading>());
      expect(states.last, isA<AuthUnauthenticated>());
    });
  });
}
