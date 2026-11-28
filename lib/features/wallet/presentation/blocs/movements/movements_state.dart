import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

/// Reto 4: Opciones de filtrado en la capa de presentación.
enum MovementFilter { all, income, expense }

/// Jerarquía sellada de estados exclusivos para el flujo de movimientos.
sealed class MovementsState extends Equatable {
  const MovementsState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial previo al arranque del flujo.
final class MovementsInitial extends MovementsState {
  const MovementsInitial();
}

/// Estado de carga exclusiva durante la sincronización inicial.
final class MovementsLoading extends MovementsState {
  const MovementsLoading();
}

/// Estado con datos listos para renderizar.
final class MovementsReady extends MovementsState {
  const MovementsReady({
    required this.summary,
    this.isSaving = false,
    this.filter = MovementFilter.all,
  });

  final WalletSummary summary;

  /// Reto 2: Indica si una operación de guardado asíncrona está en proceso.
  final bool isSaving;

  /// Reto 4: Filtro de movimientos seleccionado por el usuario.
  final MovementFilter filter;

  /// Reto 4: Retorna únicamente los movimientos que coinciden con el filtro activo.
  List<Movement> get visibleMovements => switch (filter) {
        MovementFilter.all => summary.movements,
        MovementFilter.income =>
          summary.movements.where((m) => m.isIncome).toList(),
        MovementFilter.expense =>
          summary.movements.where((m) => !m.isIncome).toList(),
      };

  MovementsReady copyWith({
    WalletSummary? summary,
    bool? isSaving,
    MovementFilter? filter,
  }) {
    return MovementsReady(
      summary: summary ?? this.summary,
      isSaving: isSaving ?? this.isSaving,
      filter: filter ?? this.filter,
    );
  }

  @override
  List<Object?> get props => [summary, isSaving, filter];
}

/// Estado de fallo en operaciones del BLoC.
final class MovementsFailure extends MovementsState {
  const MovementsFailure({
    required this.message,
    this.lastReadyState,
  });

  final String message;

  /// Reto 3: Mantiene la lista previa para no perder la vista en errores de alta o baja.
  final MovementsReady? lastReadyState;

  @override
  List<Object?> get props => [message, lastReadyState];
}
