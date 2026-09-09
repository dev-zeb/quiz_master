import 'package:quiz_master/core/error/result.dart';
import 'package:quiz_master/features/auth/domain/repositories/auth_repository.dart';

final class SendPasswordResetEmail {
  const SendPasswordResetEmail(this._repository);
  final AuthRepository _repository;
  Future<VoidResult> call({required String email}) {
    return _repository.sendPasswordResetEmail(email: email);
  }
}
