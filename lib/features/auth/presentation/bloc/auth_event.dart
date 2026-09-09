import 'package:equatable/equatable.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => const <Object?>[];
}

final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

final class AuthUserChanged extends AuthEvent {
  const AuthUserChanged(this.user);
  final AppUser? user;
  @override
  List<Object?> get props => <Object?>[user];
}

final class AuthStreamFailed extends AuthEvent {
  const AuthStreamFailed();
}
