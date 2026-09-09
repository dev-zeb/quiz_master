import 'package:quiz_master/core/error/result.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';
import 'package:quiz_master/features/auth/domain/repositories/auth_repository.dart';

final class SignInWithGoogle {
  const SignInWithGoogle(this._repository);
  final AuthRepository _repository;
  Future<Result<AppUser>> call() => _repository.signInWithGoogle();
}
