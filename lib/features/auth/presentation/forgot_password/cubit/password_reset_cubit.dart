import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_master/features/auth/domain/usecases/send_password_reset_email.dart';
import 'package:quiz_master/features/auth/presentation/forgot_password/cubit/password_reset_state.dart';

final class PasswordResetCubit extends Cubit<PasswordResetState> {
  PasswordResetCubit(this._sendPasswordResetEmail)
    : super(const PasswordResetInitial());
  final SendPasswordResetEmail _sendPasswordResetEmail;

  Future<void> submit(String email) async {
    emit(const PasswordResetSubmitting());
    final result = await _sendPasswordResetEmail(email: email);
    emit(
      result.fold(
        onSuccess: (_) => const PasswordResetSuccess(),
        onFailure: PasswordResetFailure.new,
      ),
    );
  }
}
