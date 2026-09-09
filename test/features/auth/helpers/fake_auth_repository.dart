import 'dart:async';

import 'package:quiz_master/core/error/result.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';
import 'package:quiz_master/features/auth/domain/repositories/auth_repository.dart';

final class FakeAuthRepository implements AuthRepository {
  final StreamController<AppUser?> authController =
      StreamController<AppUser?>.broadcast();

  AppUser? current;
  Result<AppUser>? signInResult;
  Result<AppUser>? signUpResult;
  Result<AppUser>? googleResult;
  VoidResult voidResult = const Success<void>(null);

  int signInCalls = 0;
  int signUpCalls = 0;
  int signOutCalls = 0;
  int resetCalls = 0;
  int verificationCalls = 0;
  int reloadCalls = 0;
  String? lastEmail;
  String? lastPassword;
  String? lastDisplayName;

  @override
  Stream<AppUser?> get authStateChanges => authController.stream;

  @override
  AppUser? get currentUser => current;

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    lastEmail = email;
    lastPassword = password;
    return signInResult!;
  }

  @override
  Future<Result<AppUser>> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    signUpCalls++;
    lastEmail = email;
    lastPassword = password;
    lastDisplayName = displayName;
    return signUpResult!;
  }

  @override
  Future<Result<AppUser>> signInWithGoogle() async => googleResult!;

  @override
  Future<VoidResult> signOut() async {
    signOutCalls++;
    return voidResult;
  }

  @override
  Future<VoidResult> sendPasswordResetEmail({required String email}) async {
    resetCalls++;
    lastEmail = email;
    return voidResult;
  }

  @override
  Future<VoidResult> sendEmailVerification() async {
    verificationCalls++;
    return voidResult;
  }

  @override
  Future<VoidResult> reloadCurrentUser() async {
    reloadCalls++;
    return voidResult;
  }

  Future<void> dispose() => authController.close();
}
