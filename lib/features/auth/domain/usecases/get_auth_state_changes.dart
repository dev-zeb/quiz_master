import 'package:quiz_master/features/auth/domain/entities/app_user.dart';
import 'package:quiz_master/features/auth/domain/repositories/auth_repository.dart';

final class GetAuthStateChanges {
  const GetAuthStateChanges(this._repository);
  final AuthRepository _repository;
  Stream<AppUser?> call() => _repository.authStateChanges;
}
