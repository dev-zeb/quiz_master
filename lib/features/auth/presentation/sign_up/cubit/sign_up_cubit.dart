import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_master/features/auth/domain/usecases/sign_up.dart';
import 'package:quiz_master/features/auth/presentation/sign_up/cubit/sign_up_state.dart';

final class SignUpCubit extends Cubit<SignUpState> {
  SignUpCubit(this._signUp) : super(const SignUpInitial());
  final SignUp _signUp;

  Future<void> submit({
    required String email,
    required String password,
    String? displayName,
  }) async {
    emit(const SignUpSubmitting());
    final result = await _signUp(
      email: email,
      password: password,
      displayName: displayName,
    );
    emit(
      result.fold(
        onSuccess: (_) => const SignUpSuccess(),
        onFailure: SignUpFailure.new,
      ),
    );
  }
}
