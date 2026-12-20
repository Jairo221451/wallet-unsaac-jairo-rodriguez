import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_bloc.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_event.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_state.dart';

class MockWeatherRepository extends Mock implements WeatherRepository {}

void main() {
  late MockWeatherRepository mockRepo;

  final cusco = Weather(
    city: 'Cusco',
    temperatureCelsius: 17.4,
    windSpeedKmh: 10.2,
    weatherCode: 1,
    fetchedAt: DateTime(2026, 8, 22, 10, 0),
  );

  setUp(() {
    mockRepo = MockWeatherRepository();
  });

  group('WeatherBloc con Mocktail (Sesión 09 - D5)', () {
    blocTest<WeatherBloc, WeatherState>(
      'verifica invocación exacta a fetchCurrentWeather sin tocar caché en éxito',
      setUp: () {
        when(
          () => mockRepo.fetchCurrentWeather(
            latitude: any(named: 'latitude'),
            longitude: any(named: 'longitude'),
            city: any(named: 'city'),
          ),
        ).thenAnswer((_) async => cusco);
      },
      build: () => WeatherBloc(repository: mockRepo),
      act: (bloc) => bloc.add(const WeatherRequested()),
      expect: () => [
        const WeatherLoading(),
        WeatherLoaded(cusco),
      ],
      verify: (_) {
        verify(() => mockRepo.fetchCurrentWeather()).called(1);
        verifyNever(() => mockRepo.loadCachedWeather());
      },
    );

    blocTest<WeatherBloc, WeatherState>(
      'consulta loadCachedWeather ante fallo de red y expone dato desactualizado',
      setUp: () {
        when(() => mockRepo.fetchCurrentWeather()).thenThrow(
          const WeatherException(
            reason: WeatherFailureReason.timeout,
            message: WeatherMessages.timeout,
          ),
        );
        when(() => mockRepo.loadCachedWeather())
            .thenAnswer((_) async => cusco.copyWith(isFromCache: true));
      },
      build: () => WeatherBloc(repository: mockRepo),
      act: (bloc) => bloc.add(const WeatherRequested()),
      expect: () => [
        const WeatherLoading(),
        WeatherFailure(
          message: WeatherMessages.timeout,
          reason: WeatherFailureReason.timeout,
          cachedWeather: cusco.copyWith(isFromCache: true),
        ),
      ],
      verify: (_) {
        verify(() => mockRepo.fetchCurrentWeather()).called(1);
        verify(() => mockRepo.loadCachedWeather()).called(1);
      },
    );

    blocTest<WeatherBloc, WeatherState>(
      'WeatherRetryRequested vuelve a invocar fetchCurrentWeather y recupera estado',
      setUp: () {
        var callCount = 0;
        when(() => mockRepo.fetchCurrentWeather()).thenAnswer((_) async {
          callCount++;
          if (callCount == 1) {
            throw const WeatherException(
              reason: WeatherFailureReason.noConnection,
              message: WeatherMessages.noConnection,
            );
          }
          return cusco;
        });
        when(() => mockRepo.loadCachedWeather()).thenAnswer((_) async => null);
      },
      build: () => WeatherBloc(repository: mockRepo),
      act: (bloc) async {
        bloc.add(const WeatherRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const WeatherRetryRequested());
      },
      expect: () => [
        const WeatherLoading(),
        const WeatherFailure(
          message: WeatherMessages.noConnection,
          reason: WeatherFailureReason.noConnection,
        ),
        const WeatherLoading(),
        WeatherLoaded(cusco),
      ],
      verify: (_) {
        verify(() => mockRepo.fetchCurrentWeather()).called(2);
      },
    );
  });
}
