import 'package:equatable/equatable.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';

/// Global session truth only. Unauthenticated users remain valid app guests.
sealed class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => const <Object?>[];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);
  final AppUser user;
  @override
  List<Object?> get props => <Object?>[user];
}
