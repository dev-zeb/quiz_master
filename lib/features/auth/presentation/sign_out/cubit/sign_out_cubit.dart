import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_master/features/auth/domain/usecases/sign_out.dart';
import 'package:quiz_master/features/auth/presentation/sign_out/cubit/sign_out_state.dart';

final class SignOutCubit extends Cubit<SignOutState> {
  SignOutCubit(this._signOut) : super(const SignOutInitial());
  final SignOut _signOut;
  Future<void> submit() async {
    emit(const SignOutSubmitting());
    final result = await _signOut();
    emit(
      result.fold(
        onSuccess: (_) => const SignOutSuccess(),
        onFailure: SignOutFailure.new,
      ),
    );
  }
}
