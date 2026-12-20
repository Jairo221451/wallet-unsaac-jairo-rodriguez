import 'package:equatable/equatable.dart';

/// Jerarquía sellada de intenciones del flujo de clima externo.
sealed class WeatherEvent extends Equatable {
  const WeatherEvent();

  @override
  List<Object?> get props => [];
}

/// Solicita consultar el clima actual desde la API REST.
final class WeatherRequested extends WeatherEvent {
  const WeatherRequested({
    this.latitude,
    this.longitude,
    this.city,
  });

  final double? latitude;
  final double? longitude;
  final String? city;

  @override
  List<Object?> get props => [latitude, longitude, city];
}

/// Solicita reintentar manualmente tras un fallo de red o timeout.
final class WeatherRetryRequested extends WeatherEvent {
  const WeatherRetryRequested();
}
