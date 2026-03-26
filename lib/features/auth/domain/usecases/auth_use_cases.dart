import 'package:quiz_master/features/auth/domain/entities/app_user.dart';
import 'package:quiz_master/features/auth/domain/repositories/auth_repository.dart';

class AuthUseCases {
  const AuthUseCases(this._repository);

  final AuthRepository _repository;

  Stream<AppUser?> observeAuthState() => _repository.authStateChanges();

  Future<AppUser?> signInWithGoogle() => _repository.signInWithGoogle();

  Future<AppUser?> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _repository.signInWithEmail(email: email, password: password);
  }

  Future<AppUser?> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) {
    return _repository.signUpWithEmail(
      email: email,
      password: password,
      displayName: displayName,
    );
  }

  Future<void> signOut() => _repository.signOut();

  AppUser? get currentUser => _repository.currentUser;
}
