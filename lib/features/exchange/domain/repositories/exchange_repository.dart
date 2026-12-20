import 'package:wallet_unsaac/features/exchange/domain/entities/exchange_rate.dart';

/// Reto 1 (Sesión 07): Contrato abstracto para consultar el tipo de cambio externo.
abstract interface class ExchangeRepository {
  Future<ExchangeRate> fetchLatestRate({
    String baseCurrency = 'USD',
    String targetCurrency = 'EUR',
  });
}
