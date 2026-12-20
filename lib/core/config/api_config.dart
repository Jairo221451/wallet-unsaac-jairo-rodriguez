/// Configuración centralizada de servicios REST externos inyectable por `--dart-define`.
///
/// Ninguna clave secreta se almacena en el código fuente ni en el repositorio;
/// en producción se pasan mediante `--dart-define=WEATHER_API_KEY=...`.
abstract final class ApiConfig {
  static const String weatherBaseUrl = String.fromEnvironment(
    'WEATHER_API_BASE_URL',
    defaultValue: 'https://api.open-meteo.com',
  );

  /// Reto 3 (Sesión 07): Clave opcional para servicio autenticado con `Authorization: Bearer`.
  static const String weatherApiKey = String.fromEnvironment(
    'WEATHER_API_KEY',
    defaultValue: '',
  );

  /// Reto 1 (Sesión 07): Segunda fuente REST pública sin clave (tipo de cambio).
  static const String exchangeBaseUrl = String.fromEnvironment(
    'EXCHANGE_API_BASE_URL',
    defaultValue: 'https://api.frankfurter.dev',
  );

  static const double cuscoLatitude = -13.5319;
  static const double cuscoLongitude = -71.9675;
  static const String cuscoCityName = 'Cusco';

  static const Duration requestTimeout = Duration(seconds: 8);
  static const int maxAutoRetries = 1;
}
