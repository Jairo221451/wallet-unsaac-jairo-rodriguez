import 'package:equatable/equatable.dart';

/// Entidad pura del dominio que representa la identidad mínima del usuario autenticado.
class AuthUser extends Equatable {
  const AuthUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.isAnonymous = false,
  });

  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final bool isAnonymous;

  AuthUser copyWith({
    String? displayName,
    String? photoUrl,
  }) {
    return AuthUser(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      isAnonymous: isAnonymous,
    );
  }

  @override
  List<Object?> get props => [uid, email, displayName, photoUrl, isAnonymous];
}
