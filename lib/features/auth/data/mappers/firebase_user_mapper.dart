import 'package:firebase_auth/firebase_auth.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';

extension FirebaseUserMapper on User {
  AppUser toAppUser() {
    return AppUser(
      id: uid,
      email: email ?? '',
      displayName: displayName,
      photoUrl: photoURL,
      isEmailVerified: emailVerified,
    );
  }
}
