import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';

/// Jerarquía sellada de estados del flujo de clima externo.
sealed class WeatherState extends Equatable {
  const WeatherState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial sin consulta automática (la red no bloquea la pantalla).
final class WeatherInitial extends WeatherState {
  const WeatherInitial();
}

/// Consulta HTTP en curso hacia el servicio meteorológico.
final class WeatherLoading extends WeatherState {
  const WeatherLoading();
}

/// Clima recuperado exitosamente desde el servidor remoto.
final class WeatherLoaded extends WeatherState {
  const WeatherLoaded(this.weather);

  final Weather weather;

  @override
  List<Object?> get props => [weather];
}

/// Fallo clasificado con soporte opcional de última respuesta en caché (Reto 2).
final class WeatherFailure extends WeatherState {
  const WeatherFailure({
    required this.message,
    required this.reason,
    this.cachedWeather,
  });

  final String message;
  final WeatherFailureReason reason;

  /// Si existe una respuesta previa válida, se muestra marcada como «Desactualizado».
  final Weather? cachedWeather;

  bool get hasCachedData => cachedWeather != null;

  @override
  List<Object?> get props => [message, reason, cachedWeather];
}
