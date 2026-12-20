import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';

/// Mapeador puro de respuestas JSON de Open-Meteo hacia la entidad [Weather].
abstract final class OpenMeteoMapper {
  static Weather fromJson(
    Map<String, dynamic> json, {
    required String city,
    DateTime? now,
  }) {
    final current = json['current'] ?? json['current_weather'];
    if (current is! Map<String, dynamic>) {
      throw const WeatherException(
        reason: WeatherFailureReason.invalidFormat,
        message: WeatherMessages.invalidFormat,
      );
    }

    final rawTemp = current['temperature_2m'] ?? current['temperature'];
    final rawWind = current['wind_speed_10m'] ?? current['windspeed'];
    final rawCode = current['weather_code'] ?? current['weathercode'];

    if (rawTemp is! num || rawWind is! num || rawCode is! num) {
      throw const WeatherException(
        reason: WeatherFailureReason.invalidFormat,
        message: WeatherMessages.invalidFormat,
      );
    }

    final rawTime = current['time'];
    final DateTime fetchedAt = rawTime is String
        ? (DateTime.tryParse(rawTime) ?? (now ?? DateTime.now()))
        : (now ?? DateTime.now());

    return Weather(
      city: city,
      temperatureCelsius: rawTemp.toDouble(),
      windSpeedKmh: rawWind.toDouble(),
      weatherCode: rawCode.toInt(),
      fetchedAt: fetchedAt,
    );
  }
}
