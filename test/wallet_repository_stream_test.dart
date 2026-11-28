import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

void main() {
  group('WalletRepository Streams (Sesión 05 y Retos)', () {
    test('watchSummary emite resumen inicial y notificaciones reactivas', () async {
      final repository = InMemoryWalletRepository(
        latency: Duration.zero,
        movements: [
          Movement(
            id: 'm-1',
            title: 'Sueldo',
            category: 'Trabajo',
            amount: 1000,
            type: MovementType.income,
            date: DateTime(2026, 11, 1),
          ),
        ],
      );
      addTearDown(repository.dispose);

      final emissions = <int>[];
      final subscription = repository.watchSummary().listen((summary) {
        emissions.add(summary.movements.length);
      });

      await Future<void>.delayed(Duration.zero);
      expect(emissions, [1]);

      // Agregar movimiento
      await repository.addMovement(Movement(
        id: 'm-2',
        title: 'Libro',
        category: 'Educación',
        amount: 50,
        type: MovementType.expense,
        date: DateTime(2026, 11, 2),
      ));
      await Future<void>.delayed(Duration.zero);
      expect(emissions, [1, 2]);

      // Eliminar movimiento
      await repository.removeMovement('m-1');
      await Future<void>.delayed(Duration.zero);
      expect(emissions, [1, 2, 1]);

      await subscription.cancel();
    });

    test('Reto 1: watchMonth filtra transacciones exclusivamente del mes solicitado', () async {
      final repository = InMemoryWalletRepository(
        latency: Duration.zero,
        movements: [
          Movement(
            id: 'nov-1',
            title: 'Gasto Noviembre',
            category: 'Varios',
            amount: 100,
            type: MovementType.expense,
            date: DateTime(2026, 11, 10),
          ),
          Movement(
            id: 'oct-1',
            title: 'Gasto Octubre',
            category: 'Varios',
            amount: 200,
            type: MovementType.expense,
            date: DateTime(2026, 10, 25),
          ),
        ],
      );
      addTearDown(repository.dispose);

      final summaryNov = await repository.watchMonth(DateTime(2026, 11, 1)).first;
      expect(summaryNov.movements.length, 1);
      expect(summaryNov.movements.first.id, 'nov-1');

      final summaryOct = await repository.watchMonth(DateTime(2026, 10, 1)).first;
      expect(summaryOct.movements.length, 1);
      expect(summaryOct.movements.first.id, 'oct-1');
    });

    test('Reto 2: softDelete excluye el movimiento de watchSummary', () async {
      final repository = InMemoryWalletRepository(
        latency: Duration.zero,
        movements: [
          Movement(
            id: 'active-1',
            title: 'Activo',
            category: 'Varios',
            amount: 100,
            type: MovementType.expense,
            date: DateTime(2026, 11, 10),
          ),
        ],
      );
      addTearDown(repository.dispose);

      final initial = await repository.watchSummary().first;
      expect(initial.movements.length, 1);

      await repository.softDelete('active-1');
      final updated = await repository.watchSummary().first;
      expect(updated.movements, isEmpty);
    });
  });
}
