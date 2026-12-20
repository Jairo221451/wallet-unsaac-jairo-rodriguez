import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_event.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_state.dart';

/// Controlador BLoC independiente para el servicio REST del clima (Sesión 07).
///
/// Está completamente desacoplado de [MovementsBloc] y de Cloud Firestore:
/// si la API externa falla, la billetera sigue funcionando sin interrupciones.
class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  WeatherBloc({required this.repository}) : super(const WeatherInitial()) {
    on<WeatherRequested>(_onRequested);
    on<WeatherRetryRequested>(_onRetryRequested);
  }

  final WeatherRepository repository;
  Weather? _lastValidWeather;

  Future<void> _onRequested(
    WeatherRequested event,
    Emitter<WeatherState> emit,
  ) async {
    await _load(
      emit,
      latitude: event.latitude,
      longitude: event.longitude,
      city: event.city,
    );
  }

  Future<void> _onRetryRequested(
    WeatherRetryRequested event,
    Emitter<WeatherState> emit,
  ) async {
    await _load(emit);
  }

  Future<void> _load(
    Emitter<WeatherState> emit, {
    double? latitude,
    double? longitude,
    String? city,
  }) async {
    emit(const WeatherLoading());
    try {
      final weather = await repository.fetchCurrentWeather(
        latitude: latitude,
        longitude: longitude,
        city: city,
      );
      _lastValidWeather = weather.copyWith(isFromCache: true);
      if (!emit.isDone) {
        emit(WeatherLoaded(weather));
      }
    } on WeatherException catch (e) {
      final cached = _lastValidWeather ?? await repository.loadCachedWeather();
      if (!emit.isDone) {
        emit(WeatherFailure(
          message: e.message,
          reason: e.reason,
          cachedWeather: cached?.copyWith(isFromCache: true),
        ));
      }
    } catch (_) {
      final cached = _lastValidWeather ?? await repository.loadCachedWeather();
      if (!emit.isDone) {
        emit(WeatherFailure(
          message: WeatherMessages.unknown,
          reason: WeatherFailureReason.unknown,
          cachedWeather: cached?.copyWith(isFromCache: true),
        ));
      }
    }
  }
}
