import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

/// Controlador BLoC encargado del ciclo de vida y gestión reactiva de movimientos (Sesión 06).
class MovementsBloc extends Bloc<MovementsEvent, MovementsState> {
  MovementsBloc({required this.repository})
      : super(const MovementsInitial()) {
    on<MovementsStarted>(_onStarted);
    on<MovementAdded>(_onAdded);
    on<MovementRemoved>(_onRemoved);
    on<MovementsCleared>(_onCleared);
    on<MovementUpdated>(_onUpdated);
    on<MovementsFilterChanged>(_onFilterChanged);
    on<MovementsSearchChanged>(_onSearchChanged);
    on<MovementRestored>(_onRestored);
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

  String _currentSearch() {
    final current = state;
    if (current is MovementsReady) {
      return current.searchQuery;
    } else if (current is MovementsFailure && current.lastReadyState != null) {
      return current.lastReadyState!.searchQuery;
    }
    return '';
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
      await emit.forEach<WalletSummary>(
        repository.watchSummary(),
        onData: (summary) => MovementsReady(
          summary: summary,
          filter: _currentFilter(),
          searchQuery: _currentSearch(),
        ),
        onError: (error, stackTrace) => MovementsFailure(
          message: loadErrorMessage,
          lastReadyState: _lastReady(),
        ),
      );
    } catch (_) {
      if (!emit.isDone) {
        emit(MovementsFailure(
          message: loadErrorMessage,
          lastReadyState: _lastReady(),
        ));
      }
    }
  }

  Future<void> _onAdded(
    MovementAdded event,
    Emitter<MovementsState> emit,
  ) async {
    final last = _lastReady();
    if (last != null) {
      emit(last.copyWith(isSaving: true));
    }
    try {
      final summary = await repository.addMovement(event.movement);
      if (!emit.isDone) {
        emit(MovementsReady(
          summary: summary,
          filter: _currentFilter(),
          searchQuery: _currentSearch(),
        ));
      }
    } catch (_) {
      if (!emit.isDone) {
        emit(MovementsFailure(
          message: addErrorMessage,
          lastReadyState: last?.copyWith(isSaving: false),
        ));
      }
    }
  }

  Future<void> _onRemoved(
    MovementRemoved event,
    Emitter<MovementsState> emit,
  ) async {
    final last = _lastReady();
    if (last != null) {
      emit(last.copyWith(isSaving: true));
    }
    try {
      final summary = await repository.removeMovement(event.id);
      if (!emit.isDone) {
        emit(MovementsReady(
          summary: summary,
          filter: _currentFilter(),
          searchQuery: _currentSearch(),
        ));
      }
    } catch (_) {
      if (!emit.isDone) {
        emit(MovementsFailure(
          message: removeErrorMessage,
          lastReadyState: last?.copyWith(isSaving: false),
        ));
      }
    }
  }

  Future<void> _onCleared(
    MovementsCleared event,
    Emitter<MovementsState> emit,
  ) async {
    final last = _lastReady();
    if (last != null) {
      emit(last.copyWith(isSaving: true));
    }
    try {
      final summary = await repository.clearMovements();
      if (!emit.isDone) {
        emit(MovementsReady(
          summary: summary,
          filter: _currentFilter(),
          searchQuery: _currentSearch(),
        ));
      }
    } catch (_) {
      if (!emit.isDone) {
        emit(MovementsFailure(
          message: clearErrorMessage,
          lastReadyState: last?.copyWith(isSaving: false),
        ));
      }
    }
  }

  /// Reto 1 (Sesión 06): Actualización optimista y rollback automático ante fallo.
  Future<void> _onUpdated(
    MovementUpdated event,
    Emitter<MovementsState> emit,
  ) async {
    final last = _lastReady();
    if (last == null) return;

    final originalSummary = last.summary;
    final optimisticMovements = last.summary.movements.map((m) {
      return m.id == event.movement.id ? event.movement : m;
    }).toList();

    // 1. Actualización inmediata en UI
    emit(last.copyWith(
      summary: WalletSummary(movements: optimisticMovements),
      isSaving: true,
    ));

    try {
      final summary = await repository.updateMovement(event.movement);
      if (!emit.isDone) {
        emit(last.copyWith(
          summary: summary,
          isSaving: false,
        ));
      }
    } catch (_) {
      // 2. Rollback automático ante excepción
      if (!emit.isDone) {
        emit(MovementsFailure(
          message: updateErrorMessage,
          lastReadyState: last.copyWith(
            summary: originalSummary,
            isSaving: false,
          ),
        ));
      }
    }
  }

  void _onFilterChanged(
    MovementsFilterChanged event,
    Emitter<MovementsState> emit,
  ) {
    final last = _lastReady();
    if (last != null) {
      emit(last.copyWith(filter: event.filter));
    }
  }

  void _onSearchChanged(
    MovementsSearchChanged event,
    Emitter<MovementsState> emit,
  ) {
    final last = _lastReady();
    if (last != null) {
      emit(last.copyWith(searchQuery: event.query));
    }
  }

  Future<void> _onRestored(
    MovementRestored event,
    Emitter<MovementsState> emit,
  ) async {
    final last = _lastReady();
    if (last != null) {
      emit(last.copyWith(isSaving: true));
    }
    try {
      final summary = await repository.addMovement(event.movement);
      if (!emit.isDone) {
        emit(last?.copyWith(summary: summary, isSaving: false) ??
            MovementsReady(summary: summary));
      }
    } catch (_) {
      if (!emit.isDone) {
        emit(MovementsFailure(
          message: 'No se pudo restaurar el movimiento.',
          lastReadyState: last?.copyWith(isSaving: false),
        ));
      }
    }
  }
}
