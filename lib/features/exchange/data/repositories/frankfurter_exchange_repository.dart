import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:wallet_unsaac/core/config/api_config.dart';
import 'package:wallet_unsaac/features/exchange/data/frankfurter_mapper.dart';
import 'package:wallet_unsaac/features/exchange/domain/entities/exchange_rate.dart';
import 'package:wallet_unsaac/features/exchange/domain/repositories/exchange_repository.dart';

/// Reto 1 (Sesión 07): Segunda fuente REST pública sin clave (Frankfurter API).
///
/// Fuente: https://api.frankfurter.dev (datos abiertos del BCE, licencia MIT).
class FrankfurterExchangeRepository implements ExchangeRepository {
  FrankfurterExchangeRepository({
    http.Client? client,
    String? baseUrl,
    this.timeout = ApiConfig.requestTimeout,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.exchangeBaseUrl;

  final http.Client _client;
  final String _baseUrl;
  final Duration timeout;

  @override
  Future<ExchangeRate> fetchLatestRate({
    String baseCurrency = 'USD',
    String targetCurrency = 'EUR',
  }) async {
    final uri = Uri.parse(_baseUrl).replace(
      path: '/v1/latest',
      queryParameters: {
        'base': baseCurrency,
        'symbols': targetCurrency,
      },
    );

    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(timeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException(
        'Error HTTP ${response.statusCode} al consultar tipo de cambio.',
        uri,
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Respuesta JSON inesperada en tipo de cambio.');
    }

    return FrankfurterMapper.fromJson(decoded, targetCurrency: targetCurrency);
  }
}
