import 'package:quiz_master/core/error/app_failure.dart';
import 'package:quiz_master/core/error/result.dart';
import 'package:quiz_master/features/auth/data/datasources/firebase_auth_data_source.dart';
import 'package:quiz_master/features/auth/data/mappers/firebase_auth_failure_mapper.dart';
import 'package:quiz_master/features/auth/data/mappers/firebase_user_mapper.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';
import 'package:quiz_master/features/auth/domain/repositories/auth_repository.dart';

final class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dataSource);

  final AuthRemoteDataSource _dataSource;

  @override
  Stream<AppUser?> get authStateChanges => _dataSource.authStateChanges
      .map((user) => user?.toAppUser())
      .handleError((Object error, StackTrace stackTrace) {
        throw FirebaseAuthFailureMapper.map(error, stackTrace);
      });

  @override
  AppUser? get currentUser => _dataSource.currentUser?.toAppUser();

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) {
    return _guard(
      () async => (await _dataSource.signIn(
        email: email.trim(),
        password: password,
      )).toAppUser(),
    );
  }

  @override
  Future<Result<AppUser>> signUp({
    required String email,
    required String password,
    String? displayName,
  }) {
    return _guard(
      () async => (await _dataSource.signUp(
        email: email.trim(),
        password: password,
        displayName: displayName,
      )).toAppUser(),
    );
  }

  @override
  Future<Result<AppUser>> signInWithGoogle() {
    return _guard(
      () async => (await _dataSource.signInWithGoogle()).toAppUser(),
    );
  }

  @override
  Future<VoidResult> signOut() => _guardVoid(_dataSource.signOut);

  @override
  Future<VoidResult> sendPasswordResetEmail({required String email}) {
    return _guardVoid(
      () => _dataSource.sendPasswordResetEmail(email: email.trim()),
    );
  }

  @override
  Future<VoidResult> sendEmailVerification() {
    return _guardVoid(_dataSource.sendEmailVerification);
  }

  @override
  Future<VoidResult> reloadCurrentUser() {
    return _guardVoid(_dataSource.reloadCurrentUser);
  }

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success<T>(await action());
    } catch (error, stackTrace) {
      return FailureResult<T>(
        error is AppFailure
            ? error
            : FirebaseAuthFailureMapper.map(error, stackTrace),
      );
    }
  }

  Future<VoidResult> _guardVoid(Future<void> Function() action) {
    return _guard<void>(action);
  }
}
