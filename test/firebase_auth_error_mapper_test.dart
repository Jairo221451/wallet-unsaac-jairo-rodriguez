import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/auth/data/mappers/firebase_auth_error_mapper.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_failure.dart';

void main() {
  group('FirebaseAuthErrorMapper (Sesión 03)', () {
    test('mapea códigos estándar de Firebase a AuthException de dominio', () {
      final e1 = FirebaseAuthException(code: 'invalid-email');
      expect(
        FirebaseAuthErrorMapper.fromFirebaseAuthException(e1),
        const AuthException(
          reason: AuthFailureReason.invalidEmail,
          message: AuthMessages.invalidEmail,
        ),
      );

      final e2 = FirebaseAuthException(code: 'user-not-found');
      expect(
        FirebaseAuthErrorMapper.fromFirebaseAuthException(e2),
        const AuthException(
          reason: AuthFailureReason.userNotFound,
          message: AuthMessages.userNotFound,
        ),
      );

      final e3 = FirebaseAuthException(code: 'wrong-password');
      expect(
        FirebaseAuthErrorMapper.fromFirebaseAuthException(e3),
        const AuthException(
          reason: AuthFailureReason.wrongPassword,
          message: AuthMessages.wrongPassword,
        ),
      );

      final e4 = FirebaseAuthException(code: 'email-already-in-use');
      expect(
        FirebaseAuthErrorMapper.fromFirebaseAuthException(e4),
        const AuthException(
          reason: AuthFailureReason.emailAlreadyInUse,
          message: AuthMessages.emailAlreadyInUse,
        ),
      );

      final e5 = FirebaseAuthException(code: 'weak-password');
      expect(
        FirebaseAuthErrorMapper.fromFirebaseAuthException(e5),
        const AuthException(
          reason: AuthFailureReason.weakPassword,
          message: AuthMessages.weakPassword,
        ),
      );
    });

    test('códigos desconocidos se agrupan en unknown sin exponer datos internos', () {
      final e = FirebaseAuthException(code: 'custom-internal-code', message: 'Mensaje');
      final res = FirebaseAuthErrorMapper.fromFirebaseAuthException(e);
      expect(res.reason, AuthFailureReason.unknown);
    });
  });
}
