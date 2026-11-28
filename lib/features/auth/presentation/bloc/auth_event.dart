import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

final class AuthUserChanged extends AuthEvent {
  const AuthUserChanged(this.user);
  final AuthUser? user;

  @override
  List<Object?> get props => [user];
}

final class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({required this.email, required this.password});
  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

final class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({
    required this.email,
    required this.password,
    this.displayName,
  });
  final String email;
  final String password;
  final String? displayName;

  @override
  List<Object?> get props => [email, password, displayName];
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

final class AuthPasswordResetRequested extends AuthEvent {
  const AuthPasswordResetRequested(this.email);
  final String email;

  @override
  List<Object?> get props => [email];
}

final class AuthDisplayNameUpdated extends AuthEvent {
  const AuthDisplayNameUpdated(this.displayName);
  final String displayName;

  @override
  List<Object?> get props => [displayName];
}

final class AuthSessionExpiredDetected extends AuthEvent {
  const AuthSessionExpiredDetected();
}
