import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

/// Jerarquía sellada de intenciones del usuario sobre el flujo de movimientos.
sealed class MovementsEvent extends Equatable {
  const MovementsEvent();

  @override
  List<Object?> get props => [];
}

/// Inicia la carga del resumen financiero.
final class MovementsStarted extends MovementsEvent {
  const MovementsStarted();
}

/// Solicita agregar un nuevo movimiento.
final class MovementAdded extends MovementsEvent {
  const MovementAdded(this.movement);

  final Movement movement;

  @override
  List<Object?> get props => [movement];
}

/// Solicita eliminar un movimiento por identificador.
final class MovementRemoved extends MovementsEvent {
  const MovementRemoved(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

/// Solicita vaciar todo el historial de movimientos.
final class MovementsCleared extends MovementsEvent {
  const MovementsCleared();
}

/// Reto 1: Solicita la actualización de un movimiento existente.
final class MovementUpdated extends MovementsEvent {
  const MovementUpdated(this.movement);

  final Movement movement;

  @override
  List<Object?> get props => [movement];
}

/// Reto 4: Solicita cambiar el filtro de visualización de la lista.
final class MovementsFilterChanged extends MovementsEvent {
  const MovementsFilterChanged(this.filter);

  final MovementFilter filter;

  @override
  List<Object?> get props => [filter];
}
