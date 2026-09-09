import 'package:equatable/equatable.dart';
import 'package:quiz_master/core/error/app_failure.dart';

sealed class EmailVerificationState extends Equatable {
  const EmailVerificationState();
  @override
  List<Object?> get props => const <Object?>[];
}

final class EmailVerificationInitial extends EmailVerificationState {
  const EmailVerificationInitial();
}

final class EmailVerificationSubmitting extends EmailVerificationState {
  const EmailVerificationSubmitting();
}

final class EmailVerificationSent extends EmailVerificationState {
  const EmailVerificationSent();
}

final class EmailVerificationReloaded extends EmailVerificationState {
  const EmailVerificationReloaded();
}

final class EmailVerificationFailure extends EmailVerificationState {
  const EmailVerificationFailure(this.failure);
  final AppFailure failure;
  @override
  List<Object?> get props => <Object?>[failure];
}
