import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet_unsaac/features/weather/data/repositories/open_meteo_weather_repository.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';

void main() {
  const validOpenMeteoPayload = '''
  {
    "latitude": -13.5319,
    "longitude": -71.9675,
    "current": {
      "time": "2026-08-20T14:30",
      "temperature_2m": 18.5,
      "wind_speed_10m": 12.4,
      "weather_code": 2
    }
  }
  ''';

  group('OpenMeteoWeatherRepository (Sesión 07)', () {
    test('mapea correctamente una respuesta HTTP 200 válida', () async {
      late Uri capturedUri;
      late Map<String, String> capturedHeaders;

      final client = MockClient((request) async {
        capturedUri = request.url;
        capturedHeaders = request.headers;
        return http.Response(validOpenMeteoPayload, 200);
      });

      final repo = OpenMeteoWeatherRepository(client: client);
      final weather = await repo.fetchCurrentWeather();

      expect(capturedUri.scheme, 'https');
      expect(capturedUri.path, '/v1/forecast');
      expect(capturedUri.queryParameters['current'], contains('temperature_2m'));
      expect(capturedHeaders['Accept'], 'application/json');
      expect(capturedHeaders.containsKey('Authorization'), isFalse);

      expect(weather.city, 'Cusco');
      expect(weather.temperatureCelsius, 18.5);
      expect(weather.windSpeedKmh, 12.4);
      expect(weather.weatherCode, 2);
      expect(weather.conditionLabel, 'Parcialmente nublado');
      expect(weather.isFromCache, isFalse);
    });

    test('Reto 3: inyecta cabecera Authorization Bearer cuando apiKey está definida', () async {
      late Map<String, String> capturedHeaders;
      final client = MockClient((request) async {
        capturedHeaders = request.headers;
        return http.Response(validOpenMeteoPayload, 200);
      });

      final repo = OpenMeteoWeatherRepository(
        client: client,
        apiKey: 'tok-prueba-123',
      );
      await repo.fetchCurrentWeather();

      expect(capturedHeaders['Authorization'], 'Bearer tok-prueba-123');
    });

    test('reintenta 1 vez ante HTTP 500 y se recupera si el segundo intento responde 200', () async {
      var attempts = 0;
      final client = MockClient((request) async {
        attempts++;
        if (attempts == 1) {
          return http.Response('Internal Server Error', 500);
        }
        return http.Response(validOpenMeteoPayload, 200);
      });

      final repo = OpenMeteoWeatherRepository(client: client, maxRetries: 1);
      final weather = await repo.fetchCurrentWeather();

      expect(attempts, 2);
      expect(weather.temperatureCelsius, 18.5);
    });

    test('lanza WeatherException serverError si persiste HTTP 503 tras el reintento', () async {
      var attempts = 0;
      final client = MockClient((request) async {
        attempts++;
        return http.Response('Service Unavailable', 503);
      });

      final repo = OpenMeteoWeatherRepository(client: client, maxRetries: 1);

      await expectLater(
        () => repo.fetchCurrentWeather(),
        throwsA(
          isA<WeatherException>()
              .having((e) => e.reason, 'reason', WeatherFailureReason.serverError)
              .having((e) => e.statusCode, 'statusCode', 503),
        ),
      );
      expect(attempts, 2);
    });

    test('Reto 3: HTTP 401 no se reintenta automáticamente (1 único intento)', () async {
      var attempts = 0;
      final client = MockClient((request) async {
        attempts++;
        return http.Response('Unauthorized', 401);
      });

      final repo = OpenMeteoWeatherRepository(client: client, maxRetries: 1);

      await expectLater(
        () => repo.fetchCurrentWeather(),
        throwsA(
          isA<WeatherException>()
              .having((e) => e.reason, 'reason', WeatherFailureReason.unauthorized)
              .having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
      expect(attempts, 1);
    });

    test('HTTP 403 y 404 tampoco se reintentan automáticamente', () async {
      var attempts403 = 0;
      final repo403 = OpenMeteoWeatherRepository(
        client: MockClient((_) async {
          attempts403++;
          return http.Response('Forbidden', 403);
        }),
      );
      await expectLater(
        () => repo403.fetchCurrentWeather(),
        throwsA(
          isA<WeatherException>()
              .having((e) => e.reason, 'reason', WeatherFailureReason.forbidden),
        ),
      );
      expect(attempts403, 1);

      var attempts404 = 0;
      final repo404 = OpenMeteoWeatherRepository(
        client: MockClient((_) async {
          attempts404++;
          return http.Response('Not Found', 404);
        }),
      );
      await expectLater(
        () => repo404.fetchCurrentWeather(),
        throwsA(
          isA<WeatherException>()
              .having((e) => e.reason, 'reason', WeatherFailureReason.notFound),
        ),
      );
      expect(attempts404, 1);
    });

    test('convierte TimeoutException en WeatherFailureReason.timeout tras reintento', () async {
      var attempts = 0;
      final client = MockClient((_) async {
        attempts++;
        throw TimeoutException('Tiempo agotado');
      });

      final repo = OpenMeteoWeatherRepository(client: client, maxRetries: 1);

      await expectLater(
        () => repo.fetchCurrentWeather(),
        throwsA(
          isA<WeatherException>()
              .having((e) => e.reason, 'reason', WeatherFailureReason.timeout),
        ),
      );
      expect(attempts, 2);
    });

    test('convierte SocketException en WeatherFailureReason.noConnection', () async {
      final client = MockClient((_) async {
        throw const SocketException('Sin red');
      });

      final repo = OpenMeteoWeatherRepository(client: client, maxRetries: 1);

      await expectLater(
        () => repo.fetchCurrentWeather(),
        throwsA(
          isA<WeatherException>()
              .having((e) => e.reason, 'reason', WeatherFailureReason.noConnection),
        ),
      );
    });

    test('detecta JSON malformado como invalidFormat sin reintentar', () async {
      var attempts = 0;
      final client = MockClient((_) async {
        attempts++;
        return http.Response('{"current": "no-es-un-objeto"}', 200);
      });

      final repo = OpenMeteoWeatherRepository(client: client, maxRetries: 1);

      await expectLater(
        () => repo.fetchCurrentWeather(),
        throwsA(
          isA<WeatherException>()
              .having((e) => e.reason, 'reason', WeatherFailureReason.invalidFormat),
        ),
      );
      expect(attempts, 1);
    });

    test('Reto 2: persiste y recupera el último clima válido en SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final client = MockClient(
        (_) async => http.Response(validOpenMeteoPayload, 200),
      );

      final repo1 = OpenMeteoWeatherRepository(
        client: client,
        preferences: prefs,
      );
      await repo1.fetchCurrentWeather();

      // Nueva instancia leyendo solo de disco (caché local)
      final repo2 = OpenMeteoWeatherRepository(
        client: MockClient((_) async => http.Response('Error', 500)),
        preferences: prefs,
      );
      final cached = await repo2.loadCachedWeather();

      expect(cached, isNotNull);
      expect(cached!.city, 'Cusco');
      expect(cached.temperatureCelsius, 18.5);
      expect(cached.isFromCache, isTrue);
      expect(
        jsonDecode(prefs.getString('wallet_unsaac_cached_weather_v1')!),
        isA<Map<String, dynamic>>(),
      );
    });
  });
}
