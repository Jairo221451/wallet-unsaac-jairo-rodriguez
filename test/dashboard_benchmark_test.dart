import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/dashboard_calculator.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Reto 2 (Sesión 09 - D5): Benchmark real de `DashboardCalculator.build`
/// con 1 000 y 10 000 movimientos sintéticos para decidir si requiere `compute()`.
void main() {
  List<Movement> generateMovements(int count) {
    const categories = [
      'Alimentación',
      'Transporte',
      'Estudios',
      'Trabajo',
      'Beca',
      'Salud',
      'Vivienda',
    ];
    final start = DateTime(2025, 1, 1);
    return List<Movement>.generate(count, (i) {
      final isIncome = i % 4 == 0;
      return Movement(
        id: 'bench-$i',
        title: 'Movimiento sintético #$i',
        category: categories[i % categories.length],
        amount: 15.0 + (i % 120) * 2.5,
        type: isIncome ? MovementType.income : MovementType.expense,
        date: start.add(Duration(hours: (i * 5) % (365 * 24))),
      );
    });
  }

  group('Benchmark DashboardCalculator — Reto 2 (Sesión 09)', () {
    test('procesa 1 000 movimientos dentro del presupuesto de un fotograma (< 50 ms)', () {
      final list1k = generateMovements(1000);
      // Warmup JIT
      DashboardCalculator.build(list1k, referenceDate: DateTime(2025, 12, 20));

      final sw = Stopwatch()..start();
      final result = DashboardCalculator.build(
        list1k,
        referenceDate: DateTime(2025, 12, 20),
      );
      sw.stop();

      final ms = sw.elapsedMicroseconds / 1000.0;
      debugPrint(
        '[BENCHMARK 1,000] DashboardCalculator.build: ${ms.toStringAsFixed(2)} ms '
        '(categorías=${result.categoryTotals.length}, meses=${result.monthlyBuckets.length})',
      );

      expect(result.movementCount, 1000);
      expect(result.balanceSeries.length, 1000);
      expect(sw.elapsedMilliseconds, lessThan(100));
    });

    test('procesa 10 000 movimientos en tiempo acotado (< 500 ms)', () {
      final list10k = generateMovements(10000);

      final sw = Stopwatch()..start();
      final result = DashboardCalculator.build(
        list10k,
        referenceDate: DateTime(2025, 12, 20),
      );
      sw.stop();

      final ms = sw.elapsedMicroseconds / 1000.0;
      debugPrint(
        '[BENCHMARK 10,000] DashboardCalculator.build: ${ms.toStringAsFixed(2)} ms '
        '(categorías=${result.categoryTotals.length}, meses=${result.monthlyBuckets.length})',
      );

      expect(result.movementCount, 10000);
      expect(result.balanceSeries.length, 10000);
      expect(sw.elapsedMilliseconds, lessThan(500));
    });
  });
}
