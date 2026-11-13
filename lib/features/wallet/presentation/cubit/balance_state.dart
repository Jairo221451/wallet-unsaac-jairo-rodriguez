import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

/// Jerarquía sellada de estados para la carga del resumen financiero.
///
/// Permite tipar exhaustivamente cada estado de la interfaz:
/// - [BalanceInitial]: Estado previo a la primera consulta.
/// - [BalanceLoading]: Consulta en curso (muestra spinner / indicador).
/// - [BalanceSuccess]: Datos recuperados con éxito (muestra saldo y movimientos).
/// - [BalanceFailure]: Error de I/O o red (muestra mensaje y botón de reintento).
sealed class BalanceState extends Equatable {
  const BalanceState();

  @override
  List<Object?> get props => [];
}

final class BalanceInitial extends BalanceState {
  const BalanceInitial();
}

final class BalanceLoading extends BalanceState {
  const BalanceLoading();
}

final class BalanceSuccess extends BalanceState {
  const BalanceSuccess(this.summary);

  final WalletSummary summary;

  @override
  List<Object?> get props => [summary];
}

final class BalanceFailure extends BalanceState {
  const BalanceFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
