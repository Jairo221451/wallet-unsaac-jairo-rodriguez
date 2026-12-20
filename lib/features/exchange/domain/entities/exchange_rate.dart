import 'package:equatable/equatable.dart';

/// Reto 1 (Sesión 07): Entidad de dominio para la segunda fuente REST (tipo de cambio).
class ExchangeRate extends Equatable {
  const ExchangeRate({
    required this.baseCurrency,
    required this.targetCurrency,
    required this.rate,
    required this.date,
  });

  final String baseCurrency;
  final String targetCurrency;
  final double rate;
  final String date;

  @override
  List<Object?> get props => [baseCurrency, targetCurrency, rate, date];
}
