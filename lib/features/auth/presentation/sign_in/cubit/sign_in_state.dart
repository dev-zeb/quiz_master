import 'package:equatable/equatable.dart';
import 'package:quiz_master/core/error/app_failure.dart';

sealed class SignInState extends Equatable {
  const SignInState();
  @override
  List<Object?> get props => const <Object?>[];
}

final class SignInInitial extends SignInState {
  const SignInInitial();
}

final class SignInSubmitting extends SignInState {
  const SignInSubmitting();
}

final class SignInSuccess extends SignInState {
  const SignInSuccess();
}

final class SignInFailure extends SignInState {
  const SignInFailure(this.failure);
  final AppFailure failure;
  @override
  List<Object?> get props => <Object?>[failure];
}
