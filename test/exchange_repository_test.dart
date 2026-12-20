import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wallet_unsaac/features/exchange/data/repositories/frankfurter_exchange_repository.dart';

void main() {
  group('FrankfurterExchangeRepository — Reto 1 (Sesión 07)', () {
    test('mapea correctamente el tipo de cambio USD -> EUR', () async {
      late Uri requestedUri;
      final client = MockClient((request) async {
        requestedUri = request.url;
        return http.Response(
          '{"amount":1.0,"base":"USD","date":"2026-08-20","rates":{"EUR":0.9125}}',
          200,
        );
      });

      final repo = FrankfurterExchangeRepository(client: client);
      final rate = await repo.fetchLatestRate(
        baseCurrency: 'USD',
        targetCurrency: 'EUR',
      );

      expect(requestedUri.path, '/v1/latest');
      expect(requestedUri.queryParameters['base'], 'USD');
      expect(requestedUri.queryParameters['symbols'], 'EUR');
      expect(rate.baseCurrency, 'USD');
      expect(rate.targetCurrency, 'EUR');
      expect(rate.rate, 0.9125);
      expect(rate.date, '2026-08-20');
    });

    test('lanza ClientException ante respuesta HTTP 500', () async {
      final repo = FrankfurterExchangeRepository(
        client: MockClient((_) async => http.Response('Error', 500)),
      );

      await expectLater(
        () => repo.fetchLatestRate(),
        throwsA(isA<http.ClientException>()),
      );
    });

    test('lanza FormatException si el JSON no contiene la moneda solicitada', () async {
      final repo = FrankfurterExchangeRepository(
        client: MockClient(
          (_) async => http.Response(
            '{"amount":1.0,"base":"USD","date":"2026-08-20","rates":{}}',
            200,
          ),
        ),
      );

      await expectLater(
        () => repo.fetchLatestRate(targetCurrency: 'EUR'),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
