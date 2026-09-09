import 'package:equatable/equatable.dart';
import 'package:quiz_master/core/error/app_failure.dart';

sealed class SignUpState extends Equatable {
  const SignUpState();
  @override
  List<Object?> get props => const <Object?>[];
}

final class SignUpInitial extends SignUpState {
  const SignUpInitial();
}

final class SignUpSubmitting extends SignUpState {
  const SignUpSubmitting();
}

final class SignUpSuccess extends SignUpState {
  const SignUpSuccess();
}

final class SignUpFailure extends SignUpState {
  const SignUpFailure(this.failure);
  final AppFailure failure;
  @override
  List<Object?> get props => <Object?>[failure];
}
