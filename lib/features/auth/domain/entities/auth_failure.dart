import 'package:equatable/equatable.dart';

/// Motivos de fallo distinguidos por la lógica de dominio.
enum AuthFailureReason {
  invalidEmail,
  userDisabled,
  userNotFound,
  wrongPassword,
  emailAlreadyInUse,
  operationNotAllowed,
  weakPassword,
  networkRequestFailed,
  tooManyRequests,
  unknown,
}

/// Excepción de dominio para encapsular errores de autenticación con motivo y mensaje estable.
class AuthException extends Equatable implements Exception {
  const AuthException({
    required this.reason,
    required this.message,
  });

  final AuthFailureReason reason;
  final String message;

  @override
  List<Object?> get props => [reason, message];
}

/// Mensajes de usuario estables y centralizados para la capa de presentación.
abstract final class AuthMessages {
  static const String invalidEmail =
      'El correo electrónico no tiene un formato válido.';
  static const String userDisabled =
      'Esta cuenta ha sido inhabilitada por el administrador.';
  static const String userNotFound =
      'No existe ninguna cuenta registrada con este correo.';
  static const String wrongPassword =
      'La contraseña ingresada es incorrecta.';
  static const String emailAlreadyInUse =
      'Ya existe una cuenta registrada con este correo electrónico.';
  static const String operationNotAllowed =
      'El acceso con correo y contraseña no está habilitado en Firebase.';
  static const String weakPassword =
      'La contraseña debe tener al menos 6 caracteres.';
  static const String networkRequestFailed =
      'No hay conexión a internet o falló la comunicación.';
  static const String tooManyRequests =
      'Demasiados intentos fallidos. Inténtelo más tarde.';
  static const String unknown =
      'Ocurrió un error inesperado al procesar la autenticación.';
  static const String logoutFailed =
      'No se pudo cerrar la sesión. Inténtelo nuevamente.';
  static const String passwordResetSent =
      'Si el correo está registrado, recibirás un enlace para restablecer la contraseña.';
}
