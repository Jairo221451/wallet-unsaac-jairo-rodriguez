import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Resumen financiero que consume la pantalla principal.
///
/// Implementa [Equatable] para garantizar que dos resúmenes con la misma lista
/// de movimientos se consideren idénticos, evitando emisiones superfluas en BLoC.
class WalletSummary extends Equatable {
  const WalletSummary({required this.movements});

  final List<Movement> movements;

  double get income => movements
      .where((movement) => movement.isIncome)
      .fold(0, (total, movement) => total + movement.amount);

  double get expenses => movements
      .where((movement) => !movement.isIncome)
      .fold(0, (total, movement) => total + movement.amount);

  double get balance => income - expenses;

  bool get isEmpty => movements.isEmpty;

  @override
  List<Object?> get props => [movements];
}
