import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

/// Provider boundary for Firebase operations. Firebase types stay inside data.
abstract interface class AuthRemoteDataSource {
  Stream<User?> get authStateChanges;
  User? get currentUser;
  Future<void> initialize();
  Future<User> signIn({required String email, required String password});
  Future<User> signUp({
    required String email,
    required String password,
    String? displayName,
  });
  Future<User> signInWithGoogle();
  Future<void> signOut();
  Future<void> sendPasswordResetEmail({required String email});
  Future<void> sendEmailVerification();
  Future<void> reloadCurrentUser();
}

final class FirebaseAuthRemoteDataSource implements AuthRemoteDataSource {
  FirebaseAuthRemoteDataSource(this._firebaseAuth, this._googleSignIn);

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  bool _googleInitialized = false;

  @override
  Stream<User?> get authStateChanges => _firebaseAuth.userChanges();

  @override
  User? get currentUser => _firebaseAuth.currentUser;

  @override
  Future<void> initialize() async {
    if (!kIsWeb && !_googleInitialized) {
      await _googleSignIn.initialize();
      _googleInitialized = true;
    }
  }

  @override
  Future<User> signIn({required String email, required String password}) async {
    return _requireUser(
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      ),
    );
  }

  @override
  Future<User> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = _requireUser(credential);
    final trimmedName = displayName?.trim();
    if (trimmedName != null && trimmedName.isNotEmpty) {
      await user.updateDisplayName(trimmedName);
      await user.reload();
      return _firebaseAuth.currentUser ?? user;
    }
    return user;
  }

  @override
  Future<User> signInWithGoogle() async {
    if (kIsWeb) {
      return _requireUser(
        await _firebaseAuth.signInWithPopup(GoogleAuthProvider()),
      );
    }
    await initialize();
    final googleUser = await _googleSignIn.authenticate();
    final googleAuth = googleUser.authentication;
    return _requireUser(
      await _firebaseAuth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: googleAuth.idToken),
      ),
    );
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    if (!kIsWeb) await _googleSignIn.signOut();
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) {
    return _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'no-current-user');
    }
    await user.sendEmailVerification();
  }

  @override
  Future<void> reloadCurrentUser() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'no-current-user');
    }
    await user.reload();
  }

  User _requireUser(UserCredential credential) {
    final user = credential.user;
    if (user == null) throw FirebaseAuthException(code: 'missing-user');
    return user;
  }
}
