import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Stream<UserEntity?> get authStateChanges;
  UserEntity? get currentUser;
  
  Future<UserEntity?> signInWithEmailAndPassword(String email, String password);
  Future<UserEntity?> createUserWithEmailAndPassword(String email, String password);
  Future<UserEntity?> signInWithGoogle();
  Future<void> signOut();
  Future<void> resetPassword(String email);
  Future<UserEntity?> updateProfile({
    String? displayName,
    String? photoURL,
  });
  Future<void> deleteAccount();
  Future<void> sendEmailVerification();
  Future<bool> isEmailVerified();
}
