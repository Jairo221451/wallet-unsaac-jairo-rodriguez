import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_state.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.initialUser, this.shouldFail = false});

  AuthUser? initialUser;
  bool shouldFail;
  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();

  @override
  AuthUser? get currentUser => initialUser;

  @override
  Stream<AuthUser?> get authStateChanges => _controller.stream;

  void emitUser(AuthUser? user) {
    initialUser = user;
    _controller.add(user);
  }

  @override
  Future<AuthUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (shouldFail) {
      throw const AuthException(
        reason: AuthFailureReason.wrongPassword,
        message: AuthMessages.wrongPassword,
      );
    }
    final user = AuthUser(uid: 'uid-1', email: email, displayName: 'Jairo');
    emitUser(user);
    return user;
  }

  @override
  Future<AuthUser> registerWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (shouldFail) {
      throw const AuthException(
        reason: AuthFailureReason.emailAlreadyInUse,
        message: AuthMessages.emailAlreadyInUse,
      );
    }
    final user =
        AuthUser(uid: 'uid-new', email: email, displayName: displayName);
    emitUser(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    if (shouldFail) {
      throw const AuthException(
        reason: AuthFailureReason.unknown,
        message: AuthMessages.logoutFailed,
      );
    }
    emitUser(null);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    if (shouldFail) {
      throw const AuthException(
        reason: AuthFailureReason.userNotFound,
        message: AuthMessages.userNotFound,
      );
    }
  }

  @override
  Future<AuthUser> updateDisplayName(String displayName) async {
    if (shouldFail) {
      throw const AuthException(
        reason: AuthFailureReason.unknown,
        message: 'Fallo al actualizar',
      );
    }
    final updated = initialUser!.copyWith(displayName: displayName);
    emitUser(updated);
    return updated;
  }

  void dispose() {
    _controller.close();
  }
}

void main() {
  group('AuthBloc (Sesión 03 y Retos)', () {
    const testUser = AuthUser(
      uid: 'user-001',
      email: 'estudiante@unsaac.edu.pe',
      displayName: 'Jairo Rodriguez',
    );

    late FakeAuthRepository fakeRepo;

    setUp(() {
      fakeRepo = FakeAuthRepository();
    });

    tearDown(() {
      fakeRepo.dispose();
    });

    test('estado inicial es AuthInitial', () {
      final repo = FakeAuthRepository();
      final bloc = AuthBloc(repository: repo);
      expect(bloc.state, const AuthInitial());
      bloc.close();
      repo.dispose();
    });

    blocTest<AuthBloc, AuthState>(
      'AuthStarted con usuario emite [AuthLoading, AuthAuthenticated]',
      build: () => AuthBloc(repository: fakeRepo),
      act: (bloc) async {
        bloc.add(const AuthStarted());
        await Future<void>.delayed(Duration.zero);
        fakeRepo.emitUser(testUser);
      },
      expect: () => [
        const AuthLoading(),
        const AuthAuthenticated(user: testUser),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'AuthStarted sin usuario emite [AuthLoading, AuthUnauthenticated]',
      build: () => AuthBloc(repository: fakeRepo),
      act: (bloc) async {
        bloc.add(const AuthStarted());
        await Future<void>.delayed(Duration.zero);
        fakeRepo.emitUser(null);
      },
      expect: () => [
        const AuthLoading(),
        const AuthUnauthenticated(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'AuthLoginRequested exitoso emite [AuthLoading, AuthAuthenticated]',
      build: () => AuthBloc(repository: FakeAuthRepository()),
      act: (bloc) => bloc.add(const AuthLoginRequested(
        email: 'estudiante@unsaac.edu.pe',
        password: 'password123',
      )),
      expect: () => [
        const AuthLoading(),
        const AuthAuthenticated(
          user: AuthUser(
            uid: 'uid-1',
            email: 'estudiante@unsaac.edu.pe',
            displayName: 'Jairo',
          ),
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'AuthLoginRequested con credenciales inválidas emite [AuthLoading, AuthUnauthenticated]',
      build: () => AuthBloc(repository: FakeAuthRepository(shouldFail: true)),
      act: (bloc) => bloc.add(const AuthLoginRequested(
        email: 'estudiante@unsaac.edu.pe',
        password: 'wrong',
      )),
      expect: () => [
        const AuthLoading(),
        const AuthUnauthenticated(message: AuthMessages.wrongPassword),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'AuthRegisterRequested exitoso emite [AuthLoading, AuthAuthenticated]',
      build: () => AuthBloc(repository: FakeAuthRepository()),
      act: (bloc) => bloc.add(const AuthRegisterRequested(
        email: 'nuevo@unsaac.edu.pe',
        password: 'password123',
        displayName: 'Nuevo Alumno',
      )),
      expect: () => [
        const AuthLoading(),
        const AuthAuthenticated(
          user: AuthUser(
            uid: 'uid-new',
            email: 'nuevo@unsaac.edu.pe',
            displayName: 'Nuevo Alumno',
          ),
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'AuthRegisterRequested con correo duplicado emite [AuthLoading, AuthUnauthenticated]',
      build: () => AuthBloc(repository: FakeAuthRepository(shouldFail: true)),
      act: (bloc) => bloc.add(const AuthRegisterRequested(
        email: 'estudiante@unsaac.edu.pe',
        password: 'password123',
      )),
      expect: () => [
        const AuthLoading(),
        const AuthUnauthenticated(message: AuthMessages.emailAlreadyInUse),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'AuthLogoutRequested exitoso emite AuthUnauthenticated',
      build: () => AuthBloc(repository: FakeAuthRepository()),
      act: (bloc) => bloc.add(const AuthLogoutRequested()),
      expect: () => [
        const AuthUnauthenticated(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'AuthLogoutRequested con fallo restaura AuthAuthenticated con mensaje',
      build: () => AuthBloc(
        repository: FakeAuthRepository(
          initialUser: testUser,
          shouldFail: true,
        ),
      ),
      seed: () => const AuthAuthenticated(user: testUser),
      act: (bloc) => bloc.add(const AuthLogoutRequested()),
      expect: () => [
        const AuthAuthenticated(
          user: testUser,
          message: AuthMessages.logoutFailed,
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'Reto 2: AuthDisplayNameUpdated actualiza el nombre y emite AuthAuthenticated',
      build: () =>
          AuthBloc(repository: FakeAuthRepository(initialUser: testUser)),
      act: (bloc) =>
          bloc.add(const AuthDisplayNameUpdated('Jairo Jaser Rodriguez')),
      expect: () => [
        const AuthAuthenticated(
          user: AuthUser(
            uid: 'user-001',
            email: 'estudiante@unsaac.edu.pe',
            displayName: 'Jairo Jaser Rodriguez',
          ),
        ),
      ],
    );
  });
}
