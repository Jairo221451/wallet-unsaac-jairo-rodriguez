import 'package:equatable/equatable.dart';

/// Filtro por tipo de movimiento en el panel de indicadores (Sesión 08).
enum DashboardTypeFilter { all, income, expense }

/// Filtro por período temporal en el panel de indicadores (Sesión 08).
enum DashboardPeriodFilter { all, last7Days, last30Days, thisMonth }

/// Total agregado por categoría para la gráfica circular y exportación CSV.
class CategoryTotal extends Equatable {
  const CategoryTotal({
    required this.category,
    required this.amount,
    required this.percentage,
  });

  final String category;
  final double amount;
  final double percentage;

  @override
  List<Object?> get props => [category, amount, percentage];
}

/// Agrupación mensual de ingresos y egresos para la gráfica de barras.
class MonthlyBucket extends Equatable {
  const MonthlyBucket({
    required this.year,
    required this.month,
    required this.label,
    required this.income,
    required this.expense,
  });

  final int year;
  final int month;
  final String label;
  final double income;
  final double expense;

  double get net => income - expense;

  @override
  List<Object?> get props => [year, month, label, income, expense];
}

/// Reto 1 (Sesión 08): Punto de la serie de saldo acumulado en el tiempo.
class BalancePoint extends Equatable {
  const BalancePoint({
    required this.date,
    required this.cumulativeBalance,
  });

  final DateTime date;
  final double cumulativeBalance;

  @override
  List<Object?> get props => [date, cumulativeBalance];
}

/// Modelo inmutable con todos los indicadores y series del Panel (Cierre D4).
class DashboardData extends Equatable {
  const DashboardData({
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
    required this.movementCount,
    required this.categoryTotals,
    required this.monthlyBuckets,
    required this.balanceSeries,
    required this.currentMonthExpense,
    required this.previousMonthExpense,
    this.expenseVariationPercent,
  });

  final double totalIncome;
  final double totalExpense;
  final double balance;
  final int movementCount;
  final List<CategoryTotal> categoryTotals;
  final List<MonthlyBucket> monthlyBuckets;
  final List<BalancePoint> balanceSeries;

  /// Reto 2: Gasto del mes actual, del mes anterior y variación porcentual.
  /// Es `null` cuando `previousMonthExpense == 0` para evitar división por cero.
  final double currentMonthExpense;
  final double previousMonthExpense;
  final double? expenseVariationPercent;

  bool get isEmpty => movementCount == 0;

  @override
  List<Object?> get props => [
        totalIncome,
        totalExpense,
        balance,
        movementCount,
        categoryTotals,
        monthlyBuckets,
        balanceSeries,
        currentMonthExpense,
        previousMonthExpense,
        expenseVariationPercent,
      ];
}
