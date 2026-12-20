import 'package:wallet_unsaac/features/exchange/domain/entities/exchange_rate.dart';

/// Reto 1 (Sesión 07): Mapeador JSON para respuestas de la API pública Frankfurter (MIT).
abstract final class FrankfurterMapper {
  static ExchangeRate fromJson(
    Map<String, dynamic> json, {
    required String targetCurrency,
  }) {
    final base = json['base'];
    final date = json['date'];
    final rates = json['rates'];
    if (base is! String || date is! String || rates is! Map<String, dynamic>) {
      throw const FormatException('Estructura JSON de tipo de cambio inválida.');
    }
    final rawRate = rates[targetCurrency];
    if (rawRate is! num) {
      throw FormatException('Moneda destino $targetCurrency ausente en respuesta.');
    }
    return ExchangeRate(
      baseCurrency: base,
      targetCurrency: targetCurrency,
      rate: rawRate.toDouble(),
      date: date,
    );
  }
}
