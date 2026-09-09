import 'package:quiz_master/features/auth/domain/entities/app_user.dart';
import 'package:quiz_master/features/auth/domain/repositories/auth_repository.dart';

final class GetCurrentUser {
  const GetCurrentUser(this._repository);
  final AuthRepository _repository;
  AppUser? call() => _repository.currentUser;
}
