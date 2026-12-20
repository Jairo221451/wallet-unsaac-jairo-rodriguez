import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Motor puro de agregación y análisis financiero para el Panel (Sesión 08).
///
/// No depende de Flutter, Firebase ni widgets, lo que permite probarlo
/// de forma determinista y medir su rendimiento con miles de movimientos.
abstract final class DashboardCalculator {
  static const List<String> _monthNames = [
    'Ene',
    'Feb',
    'Mar',
    'Abr',
    'May',
    'Jun',
    'Jul',
    'Ago',
    'Sep',
    'Oct',
    'Nov',
    'Dic',
  ];

  /// Construye un [DashboardData] aplicando filtros de tipo y período.
  static DashboardData build(
    List<Movement> movements, {
    DashboardTypeFilter typeFilter = DashboardTypeFilter.all,
    DashboardPeriodFilter periodFilter = DashboardPeriodFilter.all,
    DateTime? referenceDate,
  }) {
    final now = referenceDate ?? DateTime.now();
    final activeMovements = movements.where((m) => !m.isDeleted).toList();

    // Reto 2: Comparación mensual de egresos (mes actual vs. mes anterior)
    final prevMonthRef = DateTime(now.year, now.month - 1, 1);
    double currentMonthExpense = 0;
    double previousMonthExpense = 0;
    for (final m in activeMovements) {
      if (m.type != MovementType.expense) continue;
      if (m.date.year == now.year && m.date.month == now.month) {
        currentMonthExpense += m.amount;
      } else if (m.date.year == prevMonthRef.year &&
          m.date.month == prevMonthRef.month) {
        previousMonthExpense += m.amount;
      }
    }

    final double? expenseVariationPercent = previousMonthExpense > 0
        ? ((currentMonthExpense - previousMonthExpense) /
                previousMonthExpense) *
            100.0
        : null;

    // 1. Filtrado por período
    final periodFiltered = activeMovements.where((m) {
      return switch (periodFilter) {
        DashboardPeriodFilter.all => true,
        DashboardPeriodFilter.last7Days => !m.date.isBefore(
            DateTime(now.year, now.month, now.day)
                .subtract(const Duration(days: 6)),
          ),
        DashboardPeriodFilter.last30Days => !m.date.isBefore(
            DateTime(now.year, now.month, now.day)
                .subtract(const Duration(days: 29)),
          ),
        DashboardPeriodFilter.thisMonth =>
          m.date.year == now.year && m.date.month == now.month,
      };
    });

    // 2. Filtrado por tipo
    final filtered = periodFiltered.where((m) {
      return switch (typeFilter) {
        DashboardTypeFilter.all => true,
        DashboardTypeFilter.income => m.type == MovementType.income,
        DashboardTypeFilter.expense => m.type == MovementType.expense,
      };
    }).toList();

    if (filtered.isEmpty) {
      return DashboardData(
        totalIncome: 0,
        totalExpense: 0,
        balance: 0,
        movementCount: 0,
        categoryTotals: const [],
        monthlyBuckets: const [],
        balanceSeries: const [],
        currentMonthExpense: currentMonthExpense,
        previousMonthExpense: previousMonthExpense,
        expenseVariationPercent: expenseVariationPercent,
      );
    }

    // 3. Totales KPI, distribución por categoría y cubetas mensuales
    double totalIncome = 0;
    double totalExpense = 0;
    final Map<String, double> byCategory = {};
    final Map<int, ({int year, int month, double income, double expense})>
        byMonth = {};

    for (final m in filtered) {
      if (m.isIncome) {
        totalIncome += m.amount;
      } else {
        totalExpense += m.amount;
      }

      final catKey = m.category.trim().isEmpty ? 'Sin categoría' : m.category;
      byCategory[catKey] = (byCategory[catKey] ?? 0) + m.amount;

      final monthKey = m.date.year * 100 + m.date.month;
      final prev = byMonth[monthKey];
      byMonth[monthKey] = (
        year: m.date.year,
        month: m.date.month,
        income: (prev?.income ?? 0) + (m.isIncome ? m.amount : 0),
        expense: (prev?.expense ?? 0) + (!m.isIncome ? m.amount : 0),
      );
    }

    final double categorySum =
        byCategory.values.fold(0.0, (acc, value) => acc + value);

    final categoryTotals = byCategory.entries
        .map(
          (entry) => CategoryTotal(
            category: entry.key,
            amount: entry.value,
            percentage:
                categorySum > 0 ? (entry.value / categorySum) * 100.0 : 0.0,
          ),
        )
        .toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    final sortedMonthKeys = byMonth.keys.toList()..sort();
    final monthlyBuckets = sortedMonthKeys.map((key) {
      final bucket = byMonth[key]!;
      final shortYear = (bucket.year % 100).toString().padLeft(2, '0');
      final label = '${_monthNames[bucket.month - 1]} $shortYear';
      return MonthlyBucket(
        year: bucket.year,
        month: bucket.month,
        label: label,
        income: bucket.income,
        expense: bucket.expense,
      );
    }).toList();

    // 4. Reto 1: Serie de saldo acumulado en orden cronológico
    final chronological = List<Movement>.from(filtered)
      ..sort((a, b) {
        final cmp = a.date.compareTo(b.date);
        return cmp != 0 ? cmp : a.id.compareTo(b.id);
      });

    double runningBalance = 0;
    final balanceSeries = <BalancePoint>[];
    for (final m in chronological) {
      runningBalance += m.signedAmount;
      balanceSeries.add(
        BalancePoint(date: m.date, cumulativeBalance: runningBalance),
      );
    }

    return DashboardData(
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      balance: totalIncome - totalExpense,
      movementCount: filtered.length,
      categoryTotals: categoryTotals,
      monthlyBuckets: monthlyBuckets,
      balanceSeries: balanceSeries,
      currentMonthExpense: currentMonthExpense,
      previousMonthExpense: previousMonthExpense,
      expenseVariationPercent: expenseVariationPercent,
    );
  }

  /// Reto 3 (Sesión 08): Exportación CSV exclusivamente de totales agregados.
  ///
  /// Por privacidad, se omiten explícitamente el UID del usuario, el correo,
  /// los identificadores de documentos y los conceptos individuales.
  static String toCsv(DashboardData data) {
    final buffer = StringBuffer()
      ..writeln('categoria,monto_soles,porcentaje');
    for (final item in data.categoryTotals) {
      final safeCategory = item.category.replaceAll(',', ' ');
      buffer.writeln(
        '$safeCategory,${item.amount.toStringAsFixed(2)},${item.percentage.toStringAsFixed(1)}',
      );
    }
    return buffer.toString().trimRight();
  }
}
