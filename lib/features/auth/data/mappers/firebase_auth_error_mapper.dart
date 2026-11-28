import 'package:firebase_auth/firebase_auth.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_failure.dart';

/// Traductor de códigos de error nativos de Firebase Auth a excepciones tipadas del dominio.
abstract final class FirebaseAuthErrorMapper {
  static AuthException fromFirebaseAuthException(FirebaseAuthException exception) {
    final (reason, message) = switch (exception.code) {
      'invalid-email' => (
          AuthFailureReason.invalidEmail,
          AuthMessages.invalidEmail,
        ),
      'user-disabled' => (
          AuthFailureReason.userDisabled,
          AuthMessages.userDisabled,
        ),
      'user-not-found' => (
          AuthFailureReason.userNotFound,
          AuthMessages.userNotFound,
        ),
      'wrong-password' || 'invalid-credential' => (
          AuthFailureReason.wrongPassword,
          AuthMessages.wrongPassword,
        ),
      'email-already-in-use' => (
          AuthFailureReason.emailAlreadyInUse,
          AuthMessages.emailAlreadyInUse,
        ),
      'operation-not-allowed' => (
          AuthFailureReason.operationNotAllowed,
          AuthMessages.operationNotAllowed,
        ),
      'weak-password' => (
          AuthFailureReason.weakPassword,
          AuthMessages.weakPassword,
        ),
      'network-request-failed' => (
          AuthFailureReason.networkRequestFailed,
          AuthMessages.networkRequestFailed,
        ),
      'too-many-requests' => (
          AuthFailureReason.tooManyRequests,
          AuthMessages.tooManyRequests,
        ),
      _ => (
          AuthFailureReason.unknown,
          exception.message ?? AuthMessages.unknown,
        ),
    };

    return AuthException(reason: reason, message: message);
  }
}
