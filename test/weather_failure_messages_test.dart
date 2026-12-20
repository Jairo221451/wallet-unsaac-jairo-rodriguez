import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';

void main() {
  group('WeatherFailureReason, isTransient y etiquetas WMO (Sesión 09 - D5)', () {
    test('clasifica correctamente errores transitorios vs. no transitorios', () {
      const transient = [
        WeatherFailureReason.noConnection,
        WeatherFailureReason.timeout,
        WeatherFailureReason.serverError,
      ];
      const nonTransient = [
        WeatherFailureReason.unauthorized,
        WeatherFailureReason.forbidden,
        WeatherFailureReason.notFound,
        WeatherFailureReason.invalidFormat,
        WeatherFailureReason.unknown,
      ];

      for (final reason in transient) {
        final ex = WeatherException(reason: reason, message: 'msg');
        expect(ex.isTransient, isTrue, reason: '$reason debe ser transitorio');
      }
      for (final reason in nonTransient) {
        final ex = WeatherException(reason: reason, message: 'msg');
        expect(ex.isTransient, isFalse, reason: '$reason no debe reintentarse');
      }
    });

    test('todos los mensajes de usuario en WeatherMessages son claros y en español', () {
      final messages = [
        WeatherMessages.noConnection,
        WeatherMessages.timeout,
        WeatherMessages.unauthorized,
        WeatherMessages.forbidden,
        WeatherMessages.notFound,
        WeatherMessages.serverError,
        WeatherMessages.invalidFormat,
        WeatherMessages.unknown,
      ];

      for (final msg in messages) {
        expect(msg.trim(), isNotEmpty);
        expect(msg.contains('Exception'), isFalse);
      }
    });

    test('mapea códigos meteorológicos WMO a descripciones en español', () {
      final now = DateTime(2026, 8, 22, 12, 0);
      Weather make(int code) => Weather(
            city: 'Cusco',
            temperatureCelsius: 16.0,
            windSpeedKmh: 8.0,
            weatherCode: code,
            fetchedAt: now,
          );

      expect(make(0).conditionLabel, 'Despejado');
      expect(make(2).conditionLabel, 'Parcialmente nublado');
      expect(make(45).conditionLabel, 'Neblina');
      expect(make(63).conditionLabel, 'Lluvia');
      expect(make(73).conditionLabel, 'Nieve');
      expect(make(95).conditionLabel, 'Tormenta eléctrica');
    });
  });
}
