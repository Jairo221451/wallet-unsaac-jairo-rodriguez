import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this.repository})
      : super(const AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<AuthUserChanged>(_onUserChanged);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthPasswordResetRequested>(_onPasswordResetRequested);
    on<AuthDisplayNameUpdated>(_onDisplayNameUpdated);
    on<AuthSessionExpiredDetected>(_onSessionExpiredDetected);
  }

  final AuthRepository repository;
  StreamSubscription<dynamic>? _subscription;

  void _onSessionExpiredDetected(
    AuthSessionExpiredDetected event,
    Emitter<AuthState> emit,
  ) {
    emit(const AuthUnauthenticated(isSessionExpired: true));
  }

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    await _subscription?.cancel();
    _subscription = repository.authStateChanges.listen((user) {
      add(AuthUserChanged(user));
    });
  }

  void _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    if (event.user != null) {
      emit(AuthAuthenticated(user: event.user!));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await repository.signInWithEmailAndPassword(
        email: event.email,
        password: event.password,
      );
      if (emit.isDone) return;
      emit(AuthAuthenticated(user: user));
    } on AuthException catch (e) {
      if (emit.isDone) return;
      emit(AuthUnauthenticated(message: e.message));
    } catch (_) {
      if (emit.isDone) return;
      emit(const AuthUnauthenticated(message: AuthMessages.unknown));
    }
  }

  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await repository.registerWithEmailAndPassword(
        email: event.email,
        password: event.password,
        displayName: event.displayName,
      );
      if (emit.isDone) return;
      emit(AuthAuthenticated(user: user));
    } on AuthException catch (e) {
      if (emit.isDone) return;
      emit(AuthUnauthenticated(message: e.message));
    } catch (_) {
      if (emit.isDone) return;
      emit(const AuthUnauthenticated(message: AuthMessages.unknown));
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    final currentUser = state is AuthAuthenticated
        ? (state as AuthAuthenticated).user
        : repository.currentUser;

    try {
      await repository.signOut();
      if (emit.isDone) return;
      emit(const AuthUnauthenticated());
    } on AuthException catch (e) {
      if (emit.isDone) return;
      if (currentUser != null) {
        emit(AuthAuthenticated(user: currentUser, message: e.message));
      } else {
        emit(AuthUnauthenticated(message: e.message));
      }
    } catch (_) {
      if (emit.isDone) return;
      if (currentUser != null) {
        emit(AuthAuthenticated(
          user: currentUser,
          message: AuthMessages.logoutFailed,
        ));
      } else {
        emit(const AuthUnauthenticated(message: AuthMessages.logoutFailed));
      }
    }
  }

  Future<void> _onPasswordResetRequested(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await repository.sendPasswordResetEmail(event.email);
    } catch (_) {
      // Formativo: no revelar error por seguridad
    }
  }

  Future<void> _onDisplayNameUpdated(
    AuthDisplayNameUpdated event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final updatedUser =
          await repository.updateDisplayName(event.displayName);
      if (emit.isDone) return;
      emit(AuthAuthenticated(user: updatedUser));
    } catch (_) {
      // Ignorar o mantener estado
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
