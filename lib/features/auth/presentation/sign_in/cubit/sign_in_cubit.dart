import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_master/core/error/result.dart';
import 'package:quiz_master/features/auth/domain/usecases/sign_in.dart';
import 'package:quiz_master/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:quiz_master/features/auth/presentation/sign_in/cubit/sign_in_state.dart';

final class SignInCubit extends Cubit<SignInState> {
  SignInCubit(this._signIn, this._signInWithGoogle)
    : super(const SignInInitial());
  final SignIn _signIn;
  final SignInWithGoogle _signInWithGoogle;

  Future<void> withEmail({
    required String email,
    required String password,
  }) async {
    emit(const SignInSubmitting());
    _emitResult(await _signIn(email: email, password: password));
  }

  Future<void> withGoogle() async {
    emit(const SignInSubmitting());
    _emitResult(await _signInWithGoogle());
  }

  void _emitResult(Result<Object> result) {
    emit(
      result.fold(
        onSuccess: (_) => const SignInSuccess(),
        onFailure: SignInFailure.new,
      ),
    );
  }
}
