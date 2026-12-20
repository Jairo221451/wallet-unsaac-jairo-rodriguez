import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_bloc.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_event.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_state.dart';

class _FakeWeatherRepository implements WeatherRepository {
  _FakeWeatherRepository({this.shouldFail = false});

  bool shouldFail;
  Weather? _cached;

  static final sampleWeather = Weather(
    city: 'Cusco',
    temperatureCelsius: 17.8,
    windSpeedKmh: 9.5,
    weatherCode: 0,
    fetchedAt: DateTime(2026, 8, 20, 11, 30),
  );

  @override
  Future<Weather> fetchCurrentWeather({
    double? latitude,
    double? longitude,
    String? city,
  }) async {
    if (shouldFail) {
      throw const WeatherException(
        reason: WeatherFailureReason.serverError,
        message: WeatherMessages.serverError,
        statusCode: 500,
      );
    }
    _cached = sampleWeather.copyWith(isFromCache: true);
    return sampleWeather;
  }

  @override
  Future<Weather?> loadCachedWeather() async => _cached;
}

void main() {
  group('WeatherBloc (Sesión 07)', () {
    test('estado inicial es WeatherInitial sin disparar red automática', () {
      final bloc = WeatherBloc(repository: _FakeWeatherRepository());
      expect(bloc.state, const WeatherInitial());
      bloc.close();
    });

    blocTest<WeatherBloc, WeatherState>(
      'emite [WeatherLoading, WeatherLoaded] al consultar exitosamente',
      build: () => WeatherBloc(repository: _FakeWeatherRepository()),
      act: (bloc) => bloc.add(const WeatherRequested()),
      expect: () => [
        const WeatherLoading(),
        WeatherLoaded(_FakeWeatherRepository.sampleWeather),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'emite [WeatherLoading, WeatherFailure] sin caché cuando falla la primera vez',
      build: () => WeatherBloc(
        repository: _FakeWeatherRepository(shouldFail: true),
      ),
      act: (bloc) => bloc.add(const WeatherRequested()),
      expect: () => [
        const WeatherLoading(),
        const WeatherFailure(
          message: WeatherMessages.serverError,
          reason: WeatherFailureReason.serverError,
          cachedWeather: null,
        ),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'Reto 2: conserva último dato válido como cachedWeather cuando falla un refresco posterior',
      build: () {
        final repo = _FakeWeatherRepository();
        return WeatherBloc(repository: repo);
      },
      act: (bloc) async {
        final repo = bloc.repository as _FakeWeatherRepository;
        bloc.add(const WeatherRequested());
        await Future<void>.delayed(Duration.zero);
        repo.shouldFail = true;
        bloc.add(const WeatherRequested());
      },
      expect: () => [
        const WeatherLoading(),
        WeatherLoaded(_FakeWeatherRepository.sampleWeather),
        const WeatherLoading(),
        WeatherFailure(
          message: WeatherMessages.serverError,
          reason: WeatherFailureReason.serverError,
          cachedWeather: _FakeWeatherRepository.sampleWeather.copyWith(
            isFromCache: true,
          ),
        ),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'WeatherRetryRequested permite recuperar tras un fallo',
      build: () => WeatherBloc(
        repository: _FakeWeatherRepository(shouldFail: true),
      ),
      act: (bloc) async {
        final repo = bloc.repository as _FakeWeatherRepository;
        bloc.add(const WeatherRequested());
        await Future<void>.delayed(Duration.zero);
        repo.shouldFail = false;
        bloc.add(const WeatherRetryRequested());
      },
      expect: () => [
        const WeatherLoading(),
        const WeatherFailure(
          message: WeatherMessages.serverError,
          reason: WeatherFailureReason.serverError,
        ),
        const WeatherLoading(),
        WeatherLoaded(_FakeWeatherRepository.sampleWeather),
      ],
    );
  });
}
