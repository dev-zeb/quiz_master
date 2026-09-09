import 'package:quiz_master/core/error/result.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';

abstract interface class AuthRepository {
  Stream<AppUser?> get authStateChanges;

  AppUser? get currentUser;

  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  });

  Future<Result<AppUser>> signUp({
    required String email,
    required String password,
    String? displayName,
  });

  Future<Result<AppUser>> signInWithGoogle();

  Future<VoidResult> signOut();

  Future<VoidResult> sendPasswordResetEmail({required String email});

  Future<VoidResult> sendEmailVerification();

  Future<VoidResult> reloadCurrentUser();
}
