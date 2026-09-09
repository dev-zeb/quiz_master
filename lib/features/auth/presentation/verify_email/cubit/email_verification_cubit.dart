import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_master/features/auth/domain/usecases/reload_current_user.dart';
import 'package:quiz_master/features/auth/domain/usecases/send_email_verification.dart';
import 'package:quiz_master/features/auth/presentation/verify_email/cubit/email_verification_state.dart';

final class EmailVerificationCubit extends Cubit<EmailVerificationState> {
  EmailVerificationCubit(this._send, this._reload)
    : super(const EmailVerificationInitial());
  final SendEmailVerification _send;
  final ReloadCurrentUser _reload;

  Future<void> send() async {
    emit(const EmailVerificationSubmitting());
    final result = await _send();
    emit(
      result.fold(
        onSuccess: (_) => const EmailVerificationSent(),
        onFailure: EmailVerificationFailure.new,
      ),
    );
  }

  Future<void> reload() async {
    emit(const EmailVerificationSubmitting());
    final result = await _reload();
    emit(
      result.fold(
        onSuccess: (_) => const EmailVerificationReloaded(),
        onFailure: EmailVerificationFailure.new,
      ),
    );
  }
}
