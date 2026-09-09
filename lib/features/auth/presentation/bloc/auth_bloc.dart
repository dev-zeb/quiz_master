import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';
import 'package:quiz_master/features/auth/domain/usecases/get_auth_state_changes.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_event.dart';
import 'package:quiz_master/features/auth/presentation/bloc/auth_state.dart';

/// Owns session observation only; form and account operations use focused
/// cubits so the provider stream remains the single session authority.
final class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._getAuthStateChanges) : super(const AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<AuthUserChanged>(_onUserChanged);
    on<AuthStreamFailed>((_, emit) => emit(const AuthUnauthenticated()));
  }

  final GetAuthStateChanges _getAuthStateChanges;
  StreamSubscription<AppUser?>? _subscription;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    await _subscription?.cancel();
    _subscription = _getAuthStateChanges().listen(
      (user) => add(AuthUserChanged(user)),
      onError: (_, _) => add(const AuthStreamFailed()),
    );
  }

  void _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    final user = event.user;
    emit(user == null ? const AuthUnauthenticated() : AuthAuthenticated(user));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
