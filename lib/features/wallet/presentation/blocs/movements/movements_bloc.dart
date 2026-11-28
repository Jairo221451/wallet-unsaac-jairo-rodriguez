import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

/// Controlador BLoC encargado del ciclo de vida y gestión de estado de movimientos.
class MovementsBloc extends Bloc<MovementsEvent, MovementsState> {
  MovementsBloc({required this.repository})
      : super(const MovementsInitial()) {
    on<MovementsStarted>(_onStarted);
    on<MovementAdded>(_onAdded);
    on<MovementRemoved>(_onRemoved);
    on<MovementsCleared>(_onCleared);
    on<MovementUpdated>(_onUpdated);
    on<MovementsFilterChanged>(_onFilterChanged);
  }

  final WalletRepository repository;

  static const String loadErrorMessage =
      'No se pudo cargar el resumen de movimientos.';
  static const String addErrorMessage =
      'No se pudo registrar el movimiento.';
  static const String removeErrorMessage =
      'No se pudo eliminar el movimiento.';
  static const String clearErrorMessage =
      'No se pudo vaciar el historial.';
  static const String updateErrorMessage =
      'No se pudo actualizar el movimiento.';

  MovementFilter _currentFilter() {
    final current = state;
    if (current is MovementsReady) {
      return current.filter;
    } else if (current is MovementsFailure && current.lastReadyState != null) {
      return current.lastReadyState!.filter;
    }
    return MovementFilter.all;
  }

  MovementsReady? _lastReady() {
    final current = state;
    if (current is MovementsReady) {
      return current;
    } else if (current is MovementsFailure) {
      return current.lastReadyState;
    }
    return null;
  }

  Future<void> _onStarted(
    MovementsStarted event,
    Emitter<MovementsState> emit,
  ) async {
    emit(const MovementsLoading());
    try {
      final summary = await repository.loadSummary();
      if (!emit.isDone) {
        emit(MovementsReady(summary: summary));
      }
    } catch (_) {
      if (!emit.isDone) {
        emit(const MovementsFailure(message: loadErrorMessage));
      }
    }
  }

  Future<void> _onAdded(
    MovementAdded event,
    Emitter<MovementsState> emit,
  ) async {
    final previousReady = _lastReady();
    final filter = _currentFilter();

    // Reto 2: Guardado visible sin ocultar la lista existente
    if (previousReady != null) {
      emit(previousReady.copyWith(isSaving: true));
    }

    try {
      final summary = await repository.addMovement(event.movement);
      if (!emit.isDone) {
        emit(MovementsReady(
          summary: summary,
          isSaving: false,
          filter: filter,
        ));
      }
    } catch (_) {
      if (!emit.isDone) {
        // Reto 3: En fallo de alta, se preserva el estado de lista y se emite Failure
        emit(MovementsFailure(
          message: addErrorMessage,
          lastReadyState: previousReady?.copyWith(isSaving: false),
        ));
      }
    }
  }

  Future<void> _onRemoved(
    MovementRemoved event,
    Emitter<MovementsState> emit,
  ) async {
    final previousReady = _lastReady();
    final filter = _currentFilter();

    if (previousReady != null) {
      emit(previousReady.copyWith(isSaving: true));
    }

    try {
      final summary = await repository.removeMovement(event.id);
      if (!emit.isDone) {
        emit(MovementsReady(
          summary: summary,
          isSaving: false,
          filter: filter,
        ));
      }
    } catch (_) {
      if (!emit.isDone) {
        emit(MovementsFailure(
          message: removeErrorMessage,
          lastReadyState: previousReady?.copyWith(isSaving: false),
        ));
      }
    }
  }

  Future<void> _onCleared(
    MovementsCleared event,
    Emitter<MovementsState> emit,
  ) async {
    final previousReady = _lastReady();

    if (previousReady != null) {
      emit(previousReady.copyWith(isSaving: true));
    }

    try {
      final summary = await repository.clearMovements();
      if (!emit.isDone) {
        emit(MovementsReady(
          summary: summary,
          isSaving: false,
          filter: MovementFilter.all,
        ));
      }
    } catch (_) {
      if (!emit.isDone) {
        emit(MovementsFailure(
          message: clearErrorMessage,
          lastReadyState: previousReady?.copyWith(isSaving: false),
        ));
      }
    }
  }

  /// Reto 1: Manejador de actualización de movimiento
  Future<void> _onUpdated(
    MovementUpdated event,
    Emitter<MovementsState> emit,
  ) async {
    final previousReady = _lastReady();
    final filter = _currentFilter();

    // Reto 2: Guardado visible
    if (previousReady != null) {
      emit(previousReady.copyWith(isSaving: true));
    }

    try {
      final summary = await repository.updateMovement(event.movement);
      if (!emit.isDone) {
        emit(MovementsReady(
          summary: summary,
          isSaving: false,
          filter: filter,
        ));
      }
    } catch (_) {
      if (!emit.isDone) {
        emit(MovementsFailure(
          message: updateErrorMessage,
          lastReadyState: previousReady?.copyWith(isSaving: false),
        ));
      }
    }
  }

  /// Reto 4: Manejador de cambio de filtro en la presentación
  void _onFilterChanged(
    MovementsFilterChanged event,
    Emitter<MovementsState> emit,
  ) {
    final current = state;
    if (current is MovementsReady) {
      emit(current.copyWith(filter: event.filter));
    } else if (current is MovementsFailure && current.lastReadyState != null) {
      emit(current.lastReadyState!.copyWith(filter: event.filter));
    }
  }
}
