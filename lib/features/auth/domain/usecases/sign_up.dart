import 'package:quiz_master/core/error/result.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';
import 'package:quiz_master/features/auth/domain/repositories/auth_repository.dart';

final class SignUp {
  const SignUp(this._repository);
  final AuthRepository _repository;
  Future<Result<AppUser>> call({
    required String email,
    required String password,
    String? displayName,
  }) => _repository.signUp(
    email: email,
    password: password,
    displayName: displayName,
  );
}
