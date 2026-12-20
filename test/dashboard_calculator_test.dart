import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/dashboard_calculator.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

void main() {
  final sampleMovements = [
    Movement(
      id: 'm1',
      title: 'Sueldo prácticas',
      category: 'Trabajo',
      amount: 1200.0,
      type: MovementType.income,
      date: DateTime(2026, 7, 5),
    ),
    Movement(
      id: 'm2',
      title: 'Almuerzos julio',
      category: 'Alimentación',
      amount: 200.0,
      type: MovementType.expense,
      date: DateTime(2026, 7, 15),
    ),
    Movement(
      id: 'm3',
      title: 'Beca comedor',
      category: 'Beca',
      amount: 500.0,
      type: MovementType.income,
      date: DateTime(2026, 8, 2),
    ),
    Movement(
      id: 'm4',
      title: 'Pasajes urbanos',
      category: 'Transporte',
      amount: 100.0,
      type: MovementType.expense,
      date: DateTime(2026, 8, 10),
    ),
    Movement(
      id: 'm5',
      title: 'Menú universitario',
      category: 'Alimentación',
      amount: 150.0,
      type: MovementType.expense,
      date: DateTime(2026, 8, 18),
    ),
  ];

  group('DashboardCalculator (Sesión 08 - Cierre D4)', () {
    test('calcula KPIs, categorías ordenadas y cubetas mensuales correctamente', () {
      final data = DashboardCalculator.build(
        sampleMovements,
        referenceDate: DateTime(2026, 8, 20),
      );

      expect(data.isEmpty, isFalse);
      expect(data.totalIncome, 1700.0);
      expect(data.totalExpense, 450.0);
      expect(data.balance, 1250.0);
      expect(data.movementCount, 5);

      // Categorías ordenadas descendentemente y porcentajes suman 100%
      expect(data.categoryTotals.first.category, 'Trabajo');
      expect(data.categoryTotals.first.amount, 1200.0);
      final totalPct = data.categoryTotals.fold(0.0, (s, c) => s + c.percentage);
      expect(totalPct, closeTo(100.0, 0.01));

      // Cubetas mensuales ordenadas cronológicamente: Jul 26, Ago 26
      expect(data.monthlyBuckets.length, 2);
      expect(data.monthlyBuckets[0].label, 'Jul 26');
      expect(data.monthlyBuckets[0].income, 1200.0);
      expect(data.monthlyBuckets[0].expense, 200.0);
      expect(data.monthlyBuckets[1].label, 'Ago 26');
      expect(data.monthlyBuckets[1].income, 500.0);
      expect(data.monthlyBuckets[1].expense, 250.0);
    });

    test('aplica filtros por tipo (solo egresos) y período (este mes)', () {
      final onlyExpenses = DashboardCalculator.build(
        sampleMovements,
        typeFilter: DashboardTypeFilter.expense,
        referenceDate: DateTime(2026, 8, 20),
      );

      expect(onlyExpenses.totalIncome, 0.0);
      expect(onlyExpenses.totalExpense, 450.0);
      expect(onlyExpenses.balance, -450.0);
      expect(onlyExpenses.movementCount, 3);
      expect(onlyExpenses.categoryTotals.first.category, 'Alimentación');
      expect(onlyExpenses.categoryTotals.first.amount, 350.0);

      final thisMonth = DashboardCalculator.build(
        sampleMovements,
        periodFilter: DashboardPeriodFilter.thisMonth,
        referenceDate: DateTime(2026, 8, 20),
      );

      expect(thisMonth.movementCount, 3);
      expect(thisMonth.totalIncome, 500.0);
      expect(thisMonth.totalExpense, 250.0);

      final last7Days = DashboardCalculator.build(
        sampleMovements,
        periodFilter: DashboardPeriodFilter.last7Days,
        referenceDate: DateTime(2026, 8, 20),
      );
      expect(last7Days.movementCount, 1);
      expect(last7Days.totalExpense, 150.0);
    });

    test('Reto 1: genera serie de saldo acumulado en orden cronológico', () {
      final reversed = sampleMovements.reversed.toList();
      final data = DashboardCalculator.build(
        reversed,
        referenceDate: DateTime(2026, 8, 20),
      );

      expect(data.balanceSeries.length, 5);
      expect(
        data.balanceSeries.map((p) => p.cumulativeBalance).toList(),
        [1200.0, 1000.0, 1500.0, 1400.0, 1250.0],
      );
    });

    test('Reto 2: calcula variación porcentual mensual y maneja división por cero', () {
      // Agosto gastos = 250, Julio gastos = 200 -> +25.0%
      final withPrev = DashboardCalculator.build(
        sampleMovements,
        referenceDate: DateTime(2026, 8, 20),
      );
      expect(withPrev.currentMonthExpense, 250.0);
      expect(withPrev.previousMonthExpense, 200.0);
      expect(withPrev.expenseVariationPercent, closeTo(25.0, 0.01));

      // Si el mes anterior no tiene gastos -> null (sin NaN ni Infinity)
      final noPrev = DashboardCalculator.build(
        [sampleMovements[4]],
        referenceDate: DateTime(2026, 8, 20),
      );
      expect(noPrev.currentMonthExpense, 150.0);
      expect(noPrev.previousMonthExpense, 0.0);
      expect(noPrev.expenseVariationPercent, isNull);
    });

    test('Reto 3: exporta CSV únicamente con totales agregados sin PII', () {
      final data = DashboardCalculator.build(
        sampleMovements,
        typeFilter: DashboardTypeFilter.expense,
        referenceDate: DateTime(2026, 8, 20),
      );

      final csv = DashboardCalculator.toCsv(data);
      final lines = csv.split('\n');

      expect(lines.first, 'categoria,monto_soles,porcentaje');
      expect(lines.length, 3);
      expect(lines[1], 'Alimentación,350.00,77.8');
      expect(lines[2], 'Transporte,100.00,22.2');
      // Garantiza ausencia de conceptos personales o identificadores
      expect(csv.contains('Menú universitario'), isFalse);
      expect(csv.contains('m5'), isFalse);
    });

    test('ignora movimientos con borrado lógico y retorna vacío si no hay registros', () {
      final deleted = sampleMovements.first.copyWith(
        deletedAt: DateTime(2026, 8, 1),
      );
      final data = DashboardCalculator.build([deleted]);
      expect(data.isEmpty, isTrue);
      expect(data.movementCount, 0);
      expect(data.categoryTotals, isEmpty);
      expect(data.monthlyBuckets, isEmpty);
      expect(data.balanceSeries, isEmpty);
    });
  });
}
