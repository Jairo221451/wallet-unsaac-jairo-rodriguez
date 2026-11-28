import 'package:firebase_auth/firebase_auth.dart';
import 'package:wallet_unsaac/features/auth/data/mappers/firebase_auth_error_mapper.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';

/// Implementación de producción respaldada por Firebase Authentication.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;

  @override
  AuthUser? get currentUser => _toAuthUser(_firebaseAuth.currentUser);

  @override
  Stream<AuthUser?> get authStateChanges =>
      _firebaseAuth.authStateChanges().map(_toAuthUser);

  @override
  Future<AuthUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException(
          reason: AuthFailureReason.unknown,
          message: AuthMessages.unknown,
        );
      }
      return _toAuthUser(user)!;
    } on FirebaseAuthException catch (e) {
      throw FirebaseAuthErrorMapper.fromFirebaseAuthException(e);
    }
  }

  @override
  Future<AuthUser> registerWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException(
          reason: AuthFailureReason.unknown,
          message: AuthMessages.unknown,
        );
      }
      if (displayName != null && displayName.trim().isNotEmpty) {
        await user.updateDisplayName(displayName.trim());
        await user.reload();
      }
      return _toAuthUser(_firebaseAuth.currentUser ?? user)!;
    } on FirebaseAuthException catch (e) {
      throw FirebaseAuthErrorMapper.fromFirebaseAuthException(e);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      throw FirebaseAuthErrorMapper.fromFirebaseAuthException(e);
    } catch (_) {
      throw const AuthException(
        reason: AuthFailureReason.unknown,
        message: AuthMessages.logoutFailed,
      );
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw FirebaseAuthErrorMapper.fromFirebaseAuthException(e);
    }
  }

  @override
  Future<AuthUser> updateDisplayName(String displayName) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw const AuthException(
          reason: AuthFailureReason.userNotFound,
          message: AuthMessages.userNotFound,
        );
      }
      await user.updateDisplayName(displayName.trim());
      await user.reload();
      return _toAuthUser(_firebaseAuth.currentUser)!;
    } on FirebaseAuthException catch (e) {
      throw FirebaseAuthErrorMapper.fromFirebaseAuthException(e);
    }
  }

  AuthUser? _toAuthUser(User? user) {
    if (user == null) return null;
    return AuthUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
      isAnonymous: user.isAnonymous,
    );
  }
}
