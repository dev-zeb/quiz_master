import 'package:quiz_master/core/error/result.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';
import 'package:quiz_master/features/auth/domain/repositories/auth_repository.dart';

final class SignIn {
  const SignIn(this._repository);
  final AuthRepository _repository;
  Future<Result<AppUser>> call({
    required String email,
    required String password,
  }) => _repository.signIn(email: email, password: password);
}
