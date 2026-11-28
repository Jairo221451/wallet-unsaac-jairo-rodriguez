import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';

/// Contrato abstracto del servicio de autenticación.
abstract interface class AuthRepository {
  /// Devuelve el usuario actualmente autenticado o null si no hay sesión activa.
  AuthUser? get currentUser;

  /// Stream reactivo que emite cambios de sesión (login, logout, reinicio).
  Stream<AuthUser?> get authStateChanges;

  /// Inicia sesión con correo electrónico y contraseña.
  Future<AuthUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Registra una nueva cuenta de usuario con credenciales y nombre opcional.
  Future<AuthUser> registerWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  });

  /// Cierra la sesión activa.
  Future<void> signOut();

  /// Reto 1: Envía correo para restablecer contraseña.
  Future<void> sendPasswordResetEmail(String email);

  /// Reto 2: Actualiza el nombre de visualización del usuario actual.
  Future<AuthUser> updateDisplayName(String displayName);
}
