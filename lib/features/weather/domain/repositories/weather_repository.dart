import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';

/// Contrato abstracto de la capa de dominio para consultar el clima externo.
abstract interface class WeatherRepository {
  /// Consulta el clima actual para las coordenadas configuradas (por defecto Cusco).
  Future<Weather> fetchCurrentWeather({
    double? latitude,
    double? longitude,
    String? city,
  });

  /// Reto 2 (Sesión 07): Recupera la última respuesta válida en caché si existe.
  Future<Weather?> loadCachedWeather();
}
