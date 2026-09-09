import 'package:quiz_master/core/error/result.dart';
import 'package:quiz_master/features/auth/domain/repositories/auth_repository.dart';

final class SendEmailVerification {
  const SendEmailVerification(this._repository);
  final AuthRepository _repository;
  Future<VoidResult> call() => _repository.sendEmailVerification();
}
