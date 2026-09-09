import 'package:equatable/equatable.dart';
import 'package:quiz_master/core/error/app_failure.dart';

sealed class SignOutState extends Equatable {
  const SignOutState();
  @override
  List<Object?> get props => const <Object?>[];
}

final class SignOutInitial extends SignOutState {
  const SignOutInitial();
}

final class SignOutSubmitting extends SignOutState {
  const SignOutSubmitting();
}

final class SignOutSuccess extends SignOutState {
  const SignOutSuccess();
}

final class SignOutFailure extends SignOutState {
  const SignOutFailure(this.failure);
  final AppFailure failure;
  @override
  List<Object?> get props => <Object?>[failure];
}
