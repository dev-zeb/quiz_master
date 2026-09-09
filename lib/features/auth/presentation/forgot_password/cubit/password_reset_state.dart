import 'package:equatable/equatable.dart';
import 'package:quiz_master/core/error/app_failure.dart';

sealed class PasswordResetState extends Equatable {
  const PasswordResetState();
  @override
  List<Object?> get props => const <Object?>[];
}

final class PasswordResetInitial extends PasswordResetState {
  const PasswordResetInitial();
}

final class PasswordResetSubmitting extends PasswordResetState {
  const PasswordResetSubmitting();
}

final class PasswordResetSuccess extends PasswordResetState {
  const PasswordResetSuccess();
}

final class PasswordResetFailure extends PasswordResetState {
  const PasswordResetFailure(this.failure);
  final AppFailure failure;
  @override
  List<Object?> get props => <Object?>[failure];
}
