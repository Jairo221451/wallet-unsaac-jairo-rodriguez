import 'package:equatable/equatable.dart';

/// Taxonomía tipada de fallos al consumir la API REST del clima.
enum WeatherFailureReason {
  noConnection,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  serverError,
  invalidFormat,
  unknown,
}

/// Excepción de dominio encapsulando motivo y mensaje estable para presentación.
class WeatherException extends Equatable implements Exception {
  const WeatherException({
    required this.reason,
    required this.message,
    this.statusCode,
  });

  final WeatherFailureReason reason;
  final String message;
  final int? statusCode;

  /// Determina si el fallo es transitorio y amerita reintento automático acotado.
  /// Códigos de cliente como 401/403/404 nunca se reintentan automáticamente.
  bool get isTransient =>
      reason == WeatherFailureReason.noConnection ||
      reason == WeatherFailureReason.timeout ||
      reason == WeatherFailureReason.serverError;

  @override
  List<Object?> get props => [reason, message, statusCode];
}

/// Mensajes de usuario centralizados para la tarjeta de clima.
abstract final class WeatherMessages {
  static const String noConnection =
      'Sin conexión con el servicio de clima. Verifica tu red e inténtalo de nuevo.';
  static const String timeout =
      'El servicio de clima tardó demasiado en responder (tiempo agotado).';
  static const String unauthorized =
      'Credenciales inválidas (HTTP 401). Verifica tu API key inyectada por --dart-define.';
  static const String forbidden =
      'Acceso denegado por el servicio de clima (HTTP 403).';
  static const String notFound =
      'Recurso de clima no encontrado en el servidor (HTTP 404).';
  static const String serverError =
      'El servicio de clima presenta fallas temporales (error del servidor 5xx).';
  static const String invalidFormat =
      'La respuesta del servicio de clima tiene un formato JSON inválido.';
  static const String unknown =
      'Ocurrió un error inesperado al consultar el clima.';
}
