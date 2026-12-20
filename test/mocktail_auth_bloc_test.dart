import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_state.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;

  const sampleUser = AuthUser(
    uid: 'uid-221451',
    email: 'jairo@unsaac.edu.pe',
    displayName: 'Jairo Rodriguez',
  );

  setUp(() {
    mockRepo = MockAuthRepository();
    when(() => mockRepo.authStateChanges)
        .thenAnswer((_) => const Stream.empty());
  });

  group('AuthBloc con Mocktail (Sesión 09 - D5)', () {
    blocTest<AuthBloc, AuthState>(
      'verifica llamada a signInWithEmailAndPassword en inicio de sesión exitoso',
      setUp: () {
        when(
          () => mockRepo.signInWithEmailAndPassword(
            email: 'jairo@unsaac.edu.pe',
            password: 'password123',
          ),
        ).thenAnswer((_) async => sampleUser);
      },
      build: () => AuthBloc(repository: mockRepo),
      act: (bloc) => bloc.add(
        const AuthLoginRequested(
          email: 'jairo@unsaac.edu.pe',
          password: 'password123',
        ),
      ),
      expect: () => const [
        AuthLoading(),
        AuthAuthenticated(user: sampleUser),
      ],
      verify: (_) {
        verify(
          () => mockRepo.signInWithEmailAndPassword(
            email: 'jairo@unsaac.edu.pe',
            password: 'password123',
          ),
        ).called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'propaga AuthException tipada cuando fallan las credenciales',
      setUp: () {
        when(
          () => mockRepo.signInWithEmailAndPassword(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenThrow(
          const AuthException(
            reason: AuthFailureReason.wrongPassword,
            message: AuthMessages.wrongPassword,
          ),
        );
      },
      build: () => AuthBloc(repository: mockRepo),
      act: (bloc) => bloc.add(
        const AuthLoginRequested(
          email: 'error@unsaac.edu.pe',
          password: 'wrong',
        ),
      ),
      expect: () => const [
        AuthLoading(),
        AuthUnauthenticated(message: AuthMessages.wrongPassword),
      ],
      verify: (_) {
        verify(
          () => mockRepo.signInWithEmailAndPassword(
            email: 'error@unsaac.edu.pe',
            password: 'wrong',
          ),
        ).called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'verifica llamada a registerWithEmailAndPassword en registro exitoso',
      setUp: () {
        when(
          () => mockRepo.registerWithEmailAndPassword(
            email: 'nuevo@unsaac.edu.pe',
            password: 'password123',
            displayName: 'Nuevo Estudiante',
          ),
        ).thenAnswer((_) async => sampleUser);
      },
      build: () => AuthBloc(repository: mockRepo),
      act: (bloc) => bloc.add(
        const AuthRegisterRequested(
          email: 'nuevo@unsaac.edu.pe',
          password: 'password123',
          displayName: 'Nuevo Estudiante',
        ),
      ),
      expect: () => const [
        AuthLoading(),
        AuthAuthenticated(user: sampleUser),
      ],
      verify: (_) {
        verify(
          () => mockRepo.registerWithEmailAndPassword(
            email: 'nuevo@unsaac.edu.pe',
            password: 'password123',
            displayName: 'Nuevo Estudiante',
          ),
        ).called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'verifica llamada a signOut al cerrar sesión',
      setUp: () {
        when(() => mockRepo.signOut()).thenAnswer((_) async {});
      },
      seed: () => const AuthAuthenticated(user: sampleUser),
      build: () => AuthBloc(repository: mockRepo),
      act: (bloc) => bloc.add(const AuthLogoutRequested()),
      expect: () => const [
        AuthUnauthenticated(),
      ],
      verify: (_) {
        verify(() => mockRepo.signOut()).called(1);
      },
    );
  });
}
