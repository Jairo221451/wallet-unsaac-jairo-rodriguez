import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/dashboard_calculator.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

void main() {
  group('DashboardCalculator casos borde (Sesión 09 - D5)', () {
    test('lista vacía produce totales en cero y colecciones vacías sin lanzar excepciones', () {
      final data = DashboardCalculator.build(const []);

      expect(data.isEmpty, isTrue);
      expect(data.totalIncome, 0.0);
      expect(data.totalExpense, 0.0);
      expect(data.balance, 0.0);
      expect(data.movementCount, 0);
      expect(data.expenseVariationPercent, isNull);
      expect(DashboardCalculator.toCsv(data), 'categoria,monto_soles,porcentaje');
    });

    test('un único egreso genera saldo negativo y 100% en su categoría', () {
      final single = [
        Movement(
          id: 'e1',
          title: 'Alquiler',
          category: 'Vivienda',
          amount: 450.5,
          type: MovementType.expense,
          date: DateTime(2026, 8, 10),
        ),
      ];

      final data = DashboardCalculator.build(
        single,
        referenceDate: DateTime(2026, 8, 20),
      );

      expect(data.balance, -450.5);
      expect(data.categoryTotals.length, 1);
      expect(data.categoryTotals.first.percentage, closeTo(100.0, 0.001));
      expect(data.balanceSeries.single.cumulativeBalance, -450.5);
    });

    test('categoría vacía o con espacios se normaliza a Sin categoría', () {
      final items = [
        Movement(
          id: 'e2',
          title: 'Compra varia',
          category: '   ',
          amount: 25.0,
          type: MovementType.expense,
          date: DateTime(2026, 8, 12),
        ),
      ];

      final data = DashboardCalculator.build(items);
      expect(data.categoryTotals.first.category, 'Sin categoría');
    });

    test('cruza frontera de año (enero vs diciembre anterior) en variación mensual', () {
      final items = [
        Movement(
          id: 'dec',
          title: 'Gasto dic',
          category: 'Otros',
          amount: 400.0,
          type: MovementType.expense,
          date: DateTime(2025, 12, 18),
        ),
        Movement(
          id: 'jan',
          title: 'Gasto ene',
          category: 'Otros',
          amount: 300.0,
          type: MovementType.expense,
          date: DateTime(2026, 1, 10),
        ),
      ];

      final data = DashboardCalculator.build(
        items,
        referenceDate: DateTime(2026, 1, 15),
      );

      expect(data.previousMonthExpense, 400.0);
      expect(data.currentMonthExpense, 300.0);
      expect(data.expenseVariationPercent, closeTo(-25.0, 0.01));
    });

    test('soporta importes muy altos sin desbordamiento y sanitiza comas en CSV', () {
      final items = [
        Movement(
          id: 'big',
          title: 'Beca investigación',
          category: 'Beca, premio',
          amount: 12500000.75,
          type: MovementType.income,
          date: DateTime(2026, 8, 5),
        ),
      ];

      final data = DashboardCalculator.build(items);
      final csv = DashboardCalculator.toCsv(data);

      expect(data.balance, 12500000.75);
      expect(csv, contains('Beca  premio,12500000.75,100.0'));
    });
  });
}
