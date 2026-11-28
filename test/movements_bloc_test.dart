import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

class FailingWalletRepository implements WalletRepository {
  @override
  Future<WalletSummary> loadSummary() async {
    throw Exception('Error simulado de carga');
  }

  @override
  Future<WalletSummary> addMovement(Movement movement) async {
    throw Exception('Error al agregar movimiento');
  }

  @override
  Future<WalletSummary> removeMovement(String id) async {
    throw Exception('Error al eliminar');
  }

  @override
  Future<WalletSummary> clearMovements() async {
    throw Exception('Error al vaciar');
  }

  @override
  Future<WalletSummary> updateMovement(Movement movement) async {
    throw Exception('Error al actualizar');
  }

  @override
  Stream<WalletSummary> watchSummary() => Stream.fromFuture(loadSummary());

  @override
  Stream<WalletSummary> watchMonth(DateTime month) => Stream.fromFuture(loadSummary());
}

void main() {
  group('MovementsBloc (Taller y Retos Sesión 02)', () {
    late List<Movement> seedMovements;
    late InMemoryWalletRepository testRepository;

    setUp(() {
      seedMovements = [
        Movement(
          id: 'test-1',
          title: 'Sueldo',
          category: 'Trabajo',
          amount: 1000,
          type: MovementType.income,
          date: DateTime(2026, 11, 1),
        ),
        Movement(
          id: 'test-2',
          title: 'Almuerzo',
          category: 'Comida',
          amount: 200,
          type: MovementType.expense,
          date: DateTime(2026, 11, 2),
        ),
      ];
      testRepository = InMemoryWalletRepository(
        latency: Duration.zero,
        movements: seedMovements,
      );
    });

    test('estado inicial es MovementsInitial', () {
      final bloc = MovementsBloc(repository: testRepository);
      expect(bloc.state, const MovementsInitial());
      bloc.close();
    });

    blocTest<MovementsBloc, MovementsState>(
      'MovementsStarted emite [MovementsLoading, MovementsReady] exitosamente',
      build: () => MovementsBloc(repository: testRepository),
      act: (bloc) => bloc.add(const MovementsStarted()),
      expect: () => [
        const MovementsLoading(),
        MovementsReady(summary: WalletSummary(movements: seedMovements)),
      ],
    );

    blocTest<MovementsBloc, MovementsState>(
      'MovementsStarted emite [MovementsLoading, MovementsFailure] si el repositorio falla',
      build: () => MovementsBloc(repository: FailingWalletRepository()),
      act: (bloc) => bloc.add(const MovementsStarted()),
      expect: () => [
        const MovementsLoading(),
        const MovementsFailure(message: MovementsBloc.loadErrorMessage),
      ],
    );

    blocTest<MovementsBloc, MovementsState>(
      'MovementAdded emite secuencia con isSaving: true y luego isSaving: false (Reto 2)',
      build: () => MovementsBloc(repository: testRepository),
      seed: () => MovementsReady(summary: WalletSummary(movements: seedMovements)),
      act: (bloc) {
        bloc.add(MovementAdded(Movement(
          id: 'test-3',
          title: 'Freelance',
          category: 'Ingreso',
          amount: 500,
          type: MovementType.income,
          date: DateTime(2026, 11, 3),
        )));
      },
      expect: () => [
        MovementsReady(
          summary: WalletSummary(movements: seedMovements),
          isSaving: true,
        ),
        predicate<MovementsState>((state) {
          if (state is! MovementsReady) return false;
          return !state.isSaving &&
              state.summary.movements.length == 3 &&
              state.summary.movements.first.id == 'test-3' &&
              state.summary.balance == 1300;
        }),
      ],
    );

    blocTest<MovementsBloc, MovementsState>(
      'MovementRemoved elimina el movimiento y recalcula el saldo',
      build: () => MovementsBloc(repository: testRepository),
      seed: () => MovementsReady(summary: WalletSummary(movements: seedMovements)),
      act: (bloc) => bloc.add(const MovementRemoved('test-2')),
      expect: () => [
        MovementsReady(
          summary: WalletSummary(movements: seedMovements),
          isSaving: true,
        ),
        predicate<MovementsState>((state) {
          if (state is! MovementsReady) return false;
          return !state.isSaving &&
              state.summary.movements.length == 1 &&
              state.summary.balance == 1000;
        }),
      ],
    );

    blocTest<MovementsBloc, MovementsState>(
      'MovementsCleared vacía la lista de movimientos',
      build: () => MovementsBloc(repository: testRepository),
      seed: () => MovementsReady(summary: WalletSummary(movements: seedMovements)),
      act: (bloc) => bloc.add(const MovementsCleared()),
      expect: () => [
        MovementsReady(
          summary: WalletSummary(movements: seedMovements),
          isSaving: true,
        ),
        predicate<MovementsState>((state) {
          if (state is! MovementsReady) return false;
          return !state.isSaving &&
              state.summary.isEmpty &&
              state.summary.balance == 0;
        }),
      ],
    );

    // Reto 1: Edición de un movimiento
    blocTest<MovementsBloc, MovementsState>(
      'Reto 1: MovementUpdated actualiza un movimiento conservando el id y recalculando saldo',
      build: () => MovementsBloc(repository: testRepository),
      seed: () => MovementsReady(summary: WalletSummary(movements: seedMovements)),
      act: (bloc) {
        final updated = seedMovements[1].copyWith(amount: 400, title: 'Almuerzo buffet');
        bloc.add(MovementUpdated(updated));
      },
      expect: () => [
        predicate<MovementsState>((state) {
          if (state is! MovementsReady) return false;
          final updatedItem = state.summary.movements[1];
          return state.isSaving &&
              updatedItem.id == 'test-2' &&
              updatedItem.title == 'Almuerzo buffet' &&
              updatedItem.amount == 400;
        }),
        predicate<MovementsState>((state) {
          if (state is! MovementsReady) return false;
          final updatedItem = state.summary.movements[1];
          return !state.isSaving &&
              updatedItem.id == 'test-2' &&
              updatedItem.title == 'Almuerzo buffet' &&
              updatedItem.amount == 400 &&
              state.summary.balance == 600; // 1000 - 400 = 600
        }),
      ],
    );

    // Reto 3: Error y preservación de lista
    blocTest<MovementsBloc, MovementsState>(
      'Reto 3: MovementAdded con fallo emite MovementsFailure preservando lastReadyState',
      build: () => MovementsBloc(repository: FailingWalletRepository()),
      seed: () => MovementsReady(summary: WalletSummary(movements: seedMovements)),
      act: (bloc) {
        bloc.add(MovementAdded(Movement(
          id: 'err-1',
          title: 'Error',
          category: 'Test',
          amount: 50,
          type: MovementType.expense,
          date: DateTime.now(),
        )));
      },
      expect: () => [
        MovementsReady(
          summary: WalletSummary(movements: seedMovements),
          isSaving: true,
        ),
        predicate<MovementsState>((state) {
          if (state is! MovementsFailure) return false;
          return state.message == MovementsBloc.addErrorMessage &&
              state.lastReadyState != null &&
              !state.lastReadyState!.isSaving &&
              state.lastReadyState!.summary.movements.length == 2;
        }),
      ],
    );

    // Reto 4: Filtros con BlocSelector
    group('Reto 4: Filtrado por tipo', () {
      blocTest<MovementsBloc, MovementsState>(
        'MovementsFilterChanged(income) filtra solo ingresos sin alterar el balance del dominio',
        build: () => MovementsBloc(repository: testRepository),
        seed: () => MovementsReady(summary: WalletSummary(movements: seedMovements)),
        act: (bloc) => bloc.add(const MovementsFilterChanged(MovementFilter.income)),
        expect: () => [
          predicate<MovementsState>((state) {
            if (state is! MovementsReady) return false;
            return state.filter == MovementFilter.income &&
                state.visibleMovements.length == 1 &&
                state.visibleMovements.first.isIncome &&
                state.summary.balance == 800; // Saldo intacto
          }),
        ],
      );

      blocTest<MovementsBloc, MovementsState>(
        'MovementsFilterChanged(expense) filtra solo egresos sin alterar el balance',
        build: () => MovementsBloc(repository: testRepository),
        seed: () => MovementsReady(summary: WalletSummary(movements: seedMovements)),
        act: (bloc) => bloc.add(const MovementsFilterChanged(MovementFilter.expense)),
        expect: () => [
          predicate<MovementsState>((state) {
            if (state is! MovementsReady) return false;
            return state.filter == MovementFilter.expense &&
                state.visibleMovements.length == 1 &&
                !state.visibleMovements.first.isIncome &&
                state.summary.balance == 800;
          }),
        ],
      );

      blocTest<MovementsBloc, MovementsState>(
        'MovementsFilterChanged(all) restaura la visualización de todos los movimientos',
        build: () => MovementsBloc(repository: testRepository),
        seed: () => MovementsReady(
          summary: WalletSummary(movements: seedMovements),
          filter: MovementFilter.expense,
        ),
        act: (bloc) => bloc.add(const MovementsFilterChanged(MovementFilter.all)),
        expect: () => [
          predicate<MovementsState>((state) {
            if (state is! MovementsReady) return false;
            return state.filter == MovementFilter.all &&
                state.visibleMovements.length == 2 &&
                state.summary.balance == 800;
          }),
        ],
      );
    });
  });
}
