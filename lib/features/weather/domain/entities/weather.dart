import 'package:equatable/equatable.dart';

/// Entidad pura de dominio que representa el estado meteorológico actual.
class Weather extends Equatable {
  const Weather({
    required this.city,
    required this.temperatureCelsius,
    required this.windSpeedKmh,
    required this.weatherCode,
    required this.fetchedAt,
    this.isFromCache = false,
  });

  final String city;
  final double temperatureCelsius;
  final double windSpeedKmh;
  final int weatherCode;
  final DateTime fetchedAt;

  /// Reto 2 (Sesión 07): Indica si el dato proviene de la caché local tras un fallo de red.
  final bool isFromCache;

  /// Traduce el código WMO de Open-Meteo a una descripción legible en español.
  String get conditionLabel => switch (weatherCode) {
        0 => 'Despejado',
        1 || 2 || 3 => 'Parcialmente nublado',
        45 || 48 => 'Neblina',
        51 || 53 || 55 => 'Llovizna',
        61 || 63 || 65 => 'Lluvia',
        71 || 73 || 75 => 'Nieve',
        80 || 81 || 82 => 'Chubascos',
        95 || 96 || 99 => 'Tormenta eléctrica',
        _ => 'Condición variable',
      };

  Weather copyWith({
    String? city,
    double? temperatureCelsius,
    double? windSpeedKmh,
    int? weatherCode,
    DateTime? fetchedAt,
    bool? isFromCache,
  }) {
    return Weather(
      city: city ?? this.city,
      temperatureCelsius: temperatureCelsius ?? this.temperatureCelsius,
      windSpeedKmh: windSpeedKmh ?? this.windSpeedKmh,
      weatherCode: weatherCode ?? this.weatherCode,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }

  Map<String, dynamic> toCacheMap() => {
        'city': city,
        'temperatureCelsius': temperatureCelsius,
        'windSpeedKmh': windSpeedKmh,
        'weatherCode': weatherCode,
        'fetchedAt': fetchedAt.toIso8601String(),
      };

  factory Weather.fromCacheMap(Map<String, dynamic> map) {
    return Weather(
      city: map['city'] as String? ?? 'Cusco',
      temperatureCelsius: (map['temperatureCelsius'] as num).toDouble(),
      windSpeedKmh: (map['windSpeedKmh'] as num).toDouble(),
      weatherCode: (map['weatherCode'] as num).toInt(),
      fetchedAt: DateTime.parse(map['fetchedAt'] as String),
      isFromCache: true,
    );
  }

  @override
  List<Object?> get props => [
        city,
        temperatureCelsius,
        windSpeedKmh,
        weatherCode,
        fetchedAt,
        isFromCache,
      ];
}
