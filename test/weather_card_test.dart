import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_bloc.dart';
import 'package:wallet_unsaac/features/weather/presentation/widgets/weather_card.dart';

class _StubWeatherRepository implements WeatherRepository {
  _StubWeatherRepository({this.shouldFail = false, this.cached});

  bool shouldFail;
  Weather? cached;

  static final cuscoWeather = Weather(
    city: 'Cusco',
    temperatureCelsius: 19.2,
    windSpeedKmh: 11.0,
    weatherCode: 0,
    fetchedAt: DateTime(2026, 8, 20, 15, 0),
  );

  @override
  Future<Weather> fetchCurrentWeather({
    double? latitude,
    double? longitude,
    String? city,
  }) async {
    if (shouldFail) {
      throw const WeatherException(
        reason: WeatherFailureReason.noConnection,
        message: WeatherMessages.noConnection,
      );
    }
    cached = cuscoWeather.copyWith(isFromCache: true);
    return cuscoWeather;
  }

  @override
  Future<Weather?> loadCachedWeather() async => cached;
}

void main() {
  Widget buildSubject(WeatherBloc bloc) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: BlocProvider<WeatherBloc>.value(
          value: bloc,
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: WeatherCard(),
          ),
        ),
      ),
    );
  }

  group('WeatherCard widget tests (Sesión 07)', () {
    testWidgets('muestra botón Consultar clima en estado inicial y carga datos al tocar', (
      tester,
    ) async {
      final repo = _StubWeatherRepository();
      final bloc = WeatherBloc(repository: repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(buildSubject(bloc));

      expect(find.text('Clima en Cusco'), findsOneWidget);
      expect(find.text('Consultar clima'), findsOneWidget);

      await tester.tap(find.text('Consultar clima'));
      await tester.pumpAndSettle();

      expect(find.text('Cusco · 19.2 °C'), findsOneWidget);
      expect(find.textContaining('Despejado'), findsOneWidget);
    });

    testWidgets('muestra error amigable y se recupera al pulsar Reintentar', (
      tester,
    ) async {
      final repo = _StubWeatherRepository(shouldFail: true);
      final bloc = WeatherBloc(repository: repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(buildSubject(bloc));

      await tester.tap(find.text('Consultar clima'));
      await tester.pumpAndSettle();

      expect(find.text(WeatherMessages.noConnection), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);

      repo.shouldFail = false;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(find.text('Cusco · 19.2 °C'), findsOneWidget);
    });

    testWidgets('Reto 2: muestra etiqueta Desactualizado con dato en caché al fallar', (
      tester,
    ) async {
      final repo = _StubWeatherRepository(
        shouldFail: true,
        cached: _StubWeatherRepository.cuscoWeather.copyWith(isFromCache: true),
      );
      final bloc = WeatherBloc(repository: repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(buildSubject(bloc));

      await tester.tap(find.text('Consultar clima'));
      await tester.pumpAndSettle();

      expect(find.text('Desactualizado'), findsOneWidget);
      expect(find.textContaining('Cusco: 19.2 °C'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
    });
  });
}
