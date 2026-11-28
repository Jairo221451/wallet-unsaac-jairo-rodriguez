import 'dart:async';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';

/// Modo local en memoria para pruebas y demostraciones académicas sin dependencias externas.
class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository({
    AuthUser? initialUser,
    bool startAuthenticated = true,
    this.latency = const Duration(milliseconds: 80),
  }) : _currentUser = initialUser ??
            (startAuthenticated
                ? const AuthUser(
                    uid: 'demo-user-001',
                    email: demoEmail,
                    displayName: demoDisplayName,
                  )
                : null) {
    _controller = StreamController<AuthUser?>.broadcast(
      onListen: () => _controller.add(_currentUser),
    );
  }

  static const String demoEmail = 'estudiante@unsaac.edu.pe';
  static const String demoPassword = 'wallet123';
  static const String demoDisplayName = 'Jairo Rodriguez';

  final Duration latency;
  AuthUser? _currentUser;
  late final StreamController<AuthUser?> _controller;

  final Map<String, ({String password, String displayName})> _registeredUsers = {
    demoEmail: (password: demoPassword, displayName: demoDisplayName),
  };

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Stream<AuthUser?> get authStateChanges => _controller.stream;

  @override
  Future<AuthUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final normalized = email.trim().toLowerCase();

    if (!normalized.contains('@') || !normalized.contains('.')) {
      throw const AuthException(
        reason: AuthFailureReason.invalidEmail,
        message: AuthMessages.invalidEmail,
      );
    }

    final record = _registeredUsers[normalized];
    if (record == null) {
      throw const AuthException(
        reason: AuthFailureReason.userNotFound,
        message: AuthMessages.userNotFound,
      );
    }

    if (record.password != password) {
      throw const AuthException(
        reason: AuthFailureReason.wrongPassword,
        message: AuthMessages.wrongPassword,
      );
    }

    final user = AuthUser(
      uid: 'user-${normalized.hashCode.abs()}',
      email: normalized,
      displayName: record.displayName,
    );
    _currentUser = user;
    _controller.add(_currentUser);
    return user;
  }

  @override
  Future<AuthUser> registerWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final normalized = email.trim().toLowerCase();

    if (!normalized.contains('@') || !normalized.contains('.')) {
      throw const AuthException(
        reason: AuthFailureReason.invalidEmail,
        message: AuthMessages.invalidEmail,
      );
    }

    if (password.length < 6) {
      throw const AuthException(
        reason: AuthFailureReason.weakPassword,
        message: AuthMessages.weakPassword,
      );
    }

    if (_registeredUsers.containsKey(normalized)) {
      throw const AuthException(
        reason: AuthFailureReason.emailAlreadyInUse,
        message: AuthMessages.emailAlreadyInUse,
      );
    }

    final name = displayName?.trim().isNotEmpty == true
        ? displayName!.trim()
        : 'Estudiante UNSAAC';

    _registeredUsers[normalized] = (password: password, displayName: name);

    final user = AuthUser(
      uid: 'user-${normalized.hashCode.abs()}',
      email: normalized,
      displayName: name,
    );
    _currentUser = user;
    _controller.add(_currentUser);
    return user;
  }

  @override
  Future<void> signOut() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    _currentUser = null;
    _controller.add(null);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    // Modo formativo: simula envío sin filtrar si existe
  }

  @override
  Future<AuthUser> updateDisplayName(String displayName) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (_currentUser == null) {
      throw const AuthException(
        reason: AuthFailureReason.userNotFound,
        message: AuthMessages.userNotFound,
      );
    }
    final updated = _currentUser!.copyWith(displayName: displayName.trim());
    _currentUser = updated;
    _registeredUsers[updated.email] = (
      password: _registeredUsers[updated.email]?.password ?? demoPassword,
      displayName: displayName.trim(),
    );
    _controller.add(updated);
    return updated;
  }

  void dispose() {
    _controller.close();
  }
}
