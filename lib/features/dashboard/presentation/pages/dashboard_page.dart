import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/dashboard/domain/dashboard_calculator.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

/// Panel de indicadores y gráficas interactivas con `fl_chart` (Sesión 08 - Cierre D4).
class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    this.referenceDate,
  });

  /// Fecha de referencia opcional para pruebas deterministas y capturas.
  final DateTime? referenceDate;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  DashboardTypeFilter _typeFilter = DashboardTypeFilter.all;
  DashboardPeriodFilter _periodFilter = DashboardPeriodFilter.all;

  static const List<Color> _chartPalette = [
    Color(0xFF7A1C1C), // Guinda UNSAAC
    Color(0xFF1D4ED8), // Azul
    Color(0xFF0F766E), // Verde azulado
    Color(0xFFD97706), // Ámbar
    Color(0xFF7C3AED), // Violeta
    Color(0xFFBE185D), // Rosa oscuro
    Color(0xFF047857), // Esmeralda
    Color(0xFF475569), // Pizarra
  ];

  Future<void> _exportCsv(DashboardData data) async {
    final csv = DashboardCalculator.toCsv(data);
    await Clipboard.setData(ClipboardData(text: csv));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Resumen CSV copiado al portapapeles (solo totales agregados).',
          ),
        ),
      );
  }

  String _formatMoney(double value) {
    final absVal = value.abs().toStringAsFixed(2);
    final parts = absVal.split('.');
    final intPart = parts[0];
    final buf = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      final posFromEnd = intPart.length - i;
      buf.write(intPart[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buf.write(',');
      }
    }
    final prefix = value < 0 ? '-S/ ' : 'S/ ';
    return '$prefix${buf.toString()}.${parts[1]}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return BlocBuilder<MovementsBloc, MovementsState>(
      builder: (context, state) {
        final readyState = switch (state) {
          MovementsReady() => state,
          MovementsFailure(:final lastReadyState) => lastReadyState,
          _ => null,
        };

        final data = readyState != null
            ? DashboardCalculator.build(
                readyState.summary.movements,
                typeFilter: _typeFilter,
                periodFilter: _periodFilter,
                referenceDate: widget.referenceDate,
              )
            : null;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 20,
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bar_chart_rounded, color: scheme.primary),
                const SizedBox(width: 8),
                const Flexible(
                  child: Text(
                    'Panel Financiero',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                  ),
                ),
              ],
            ),
            actions: [
              if (data != null && !data.isEmpty)
                IconButton(
                  tooltip: 'Exportar CSV agregado',
                  icon: const Icon(Icons.download_rounded),
                  onPressed: () => _exportCsv(data),
                ),
              const SizedBox(width: 8),
            ],
          ),
          body: switch (state) {
            MovementsInitial() || MovementsLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            MovementsFailure(:final message, :final lastReadyState)
                when lastReadyState == null =>
              _DashboardErrorView(
                message: message,
                onRetry: () => context
                    .read<MovementsBloc>()
                    .add(const MovementsStarted()),
              ),
            _ => _buildDashboardBody(context, data!),
          },
        );
      },
    );
  }

  Widget _buildDashboardBody(BuildContext context, DashboardData data) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(
          'Resumen analítico',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Indicadores y gráficas generadas en tiempo real desde tus movimientos.',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 14),

        // Filtro por tipo
        SegmentedButton<DashboardTypeFilter>(
          segments: const [
            ButtonSegment(
              value: DashboardTypeFilter.all,
              label: Text('Todos'),
              icon: Icon(Icons.apps_rounded, size: 16),
            ),
            ButtonSegment(
              value: DashboardTypeFilter.income,
              label: Text('Ingresos'),
              icon: Icon(Icons.south_west_rounded, size: 16),
            ),
            ButtonSegment(
              value: DashboardTypeFilter.expense,
              label: Text('Egresos'),
              icon: Icon(Icons.north_east_rounded, size: 16),
            ),
          ],
          selected: {_typeFilter},
          onSelectionChanged: (sel) => setState(() => _typeFilter = sel.first),
        ),
        const SizedBox(height: 10),

        // Filtro por período
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _periodChip('Todo', DashboardPeriodFilter.all),
            _periodChip('7 días', DashboardPeriodFilter.last7Days),
            _periodChip('30 días', DashboardPeriodFilter.last30Days),
            _periodChip('Este mes', DashboardPeriodFilter.thisMonth),
          ],
        ),
        const SizedBox(height: 16),

        if (data.isEmpty) ...[
          _DashboardEmptyView(
            hasActiveFilter: _typeFilter != DashboardTypeFilter.all ||
                _periodFilter != DashboardPeriodFilter.all,
            onResetFilters: () => setState(() {
              _typeFilter = DashboardTypeFilter.all;
              _periodFilter = DashboardPeriodFilter.all;
            }),
          ),
        ] else ...[
          // Tarjetas KPI (2 x 2)
          Row(
            children: [
              Expanded(
                child: _KpiCard(
                  label: 'Saldo neto',
                  value: _formatMoney(data.balance),
                  icon: Icons.account_balance_wallet_rounded,
                  accent: scheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KpiCard(
                  label: 'Movimientos',
                  value: '${data.movementCount}',
                  icon: Icons.receipt_long_rounded,
                  accent: scheme.tertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _KpiCard(
                  label: 'Ingresos',
                  value: _formatMoney(data.totalIncome),
                  icon: Icons.south_west_rounded,
                  accent: const Color(0xFF15803D),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KpiCard(
                  label: 'Egresos',
                  value: _formatMoney(data.totalExpense),
                  icon: Icons.north_east_rounded,
                  accent: const Color(0xFFB91C1C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Reto 2: Comparación de gastos mes actual vs. mes anterior
          _MonthVariationCard(
            currentExpense: data.currentMonthExpense,
            previousExpense: data.previousMonthExpense,
            variationPercent: data.expenseVariationPercent,
            formatMoney: _formatMoney,
          ),
          const SizedBox(height: 16),

          // Gráfica 1: Circular por categoría (PieChart con RepaintBoundary)
          _SectionCard(
            title: 'Distribución por categoría',
            subtitle: 'Participación porcentual sobre el filtro activo',
            child: Column(
              children: [
                RepaintBoundary(
                  child: SizedBox(
                    height: 190,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 38,
                        sections: [
                          for (var i = 0; i < data.categoryTotals.length; i++)
                            PieChartSectionData(
                              value: data.categoryTotals[i].amount,
                              color: _chartPalette[i % _chartPalette.length],
                              radius: 52,
                              title:
                                  '${data.categoryTotals[i].percentage.toStringAsFixed(0)}%',
                              titleStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < data.categoryTotals.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Container(
                          width: 11,
                          height: 11,
                          decoration: BoxDecoration(
                            color: _chartPalette[i % _chartPalette.length],
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            data.categoryTotals[i].category,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '${_formatMoney(data.categoryTotals[i].amount)} (${data.categoryTotals[i].percentage.toStringAsFixed(1)}%)',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Gráfica 2: Barras mensuales ingresos vs. egresos
          _SectionCard(
            title: 'Ingresos vs. egresos por mes',
            subtitle: 'Comparativa mensual en soles (S/)',
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: const [
                    _LegendDot(color: Color(0xFF15803D), label: 'Ingresos'),
                    SizedBox(width: 14),
                    _LegendDot(color: Color(0xFFB91C1C), label: 'Egresos'),
                  ],
                ),
                const SizedBox(height: 12),
                RepaintBoundary(
                  child: SizedBox(
                    height: 190,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: _computeMaxBarY(data.monthlyBuckets),
                        gridData: const FlGridData(
                          show: true,
                          drawVerticalLine: false,
                        ),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 44,
                              getTitlesWidget: (val, meta) => Text(
                                val.toInt().toString(),
                                style: const TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (val, meta) {
                                final idx = val.toInt();
                                if (idx < 0 ||
                                    idx >= data.monthlyBuckets.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    data.monthlyBuckets[idx].label,
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        barGroups: [
                          for (var i = 0; i < data.monthlyBuckets.length; i++)
                            BarChartGroupData(
                              x: i,
                              barsSpace: 4,
                              barRods: [
                                BarChartRodData(
                                  toY: data.monthlyBuckets[i].income,
                                  color: const Color(0xFF15803D),
                                  width: 12,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                BarChartRodData(
                                  toY: data.monthlyBuckets[i].expense,
                                  color: const Color(0xFFB91C1C),
                                  width: 12,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Reto 1: Gráfica lineal de saldo acumulado en el tiempo
          _SectionCard(
            title: 'Evolución del saldo acumulado',
            subtitle: 'Reto 1 · Serie cronológica de saldo neto (LineChart)',
            child: RepaintBoundary(
              child: SizedBox(
                height: 180,
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(
                      show: true,
                      drawVerticalLine: false,
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 44,
                          getTitlesWidget: (val, meta) => Text(
                            val.toInt().toString(),
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: math.max(
                            1,
                            (data.balanceSeries.length / 4).ceilToDouble(),
                          ),
                          getTitlesWidget: (val, meta) {
                            final idx = val.toInt();
                            if (idx < 0 || idx >= data.balanceSeries.length) {
                              return const SizedBox.shrink();
                            }
                            final d = data.balanceSeries[idx].date;
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                '${d.day}/${d.month}',
                                style: const TextStyle(fontSize: 10),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        isCurved: true,
                        color: scheme.primary,
                        barWidth: 3,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: scheme.primary.withValues(alpha: 0.14),
                        ),
                        spots: [
                          for (var i = 0; i < data.balanceSeries.length; i++)
                            FlSpot(
                              i.toDouble(),
                              data.balanceSeries[i].cumulativeBalance,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Reto 3: Botón de exportación CSV agregada
          OutlinedButton.icon(
            onPressed: () => _exportCsv(data),
            icon: const Icon(Icons.table_chart_outlined),
            label: const Text('Exportar resumen CSV agregado'),
          ),
        ],

        const SizedBox(height: 16),
        Center(
          child: Text(
            'Sesión 08 · Panel de indicadores y gráficas con fl_chart (Cierre D4)',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _periodChip(String label, DashboardPeriodFilter value) {
    return ChoiceChip(
      label: Text(label),
      selected: _periodFilter == value,
      onSelected: (_) => setState(() => _periodFilter = value),
    );
  }

  double _computeMaxBarY(List<MonthlyBucket> buckets) {
    double maxVal = 0;
    for (final b in buckets) {
      if (b.income > maxVal) maxVal = b.income;
      if (b.expense > maxVal) maxVal = b.expense;
    }
    return maxVal <= 0 ? 100 : (maxVal * 1.2);
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthVariationCard extends StatelessWidget {
  const _MonthVariationCard({
    required this.currentExpense,
    required this.previousExpense,
    required this.variationPercent,
    required this.formatMoney,
  });

  final double currentExpense;
  final double previousExpense;
  final double? variationPercent;
  final String Function(double) formatMoney;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final isIncrease = (variationPercent ?? 0) > 0;
    final badgeColor = variationPercent == null
        ? scheme.surfaceContainerHighest
        : isIncrease
            ? const Color(0xFFFEE2E2)
            : const Color(0xFFDCFCE7);
    final badgeTextColor = variationPercent == null
        ? scheme.onSurfaceVariant
        : isIncrease
            ? const Color(0xFFB91C1C)
            : const Color(0xFF15803D);

    final badgeText = variationPercent == null
        ? 'Sin referencia previa'
        : '${isIncrease ? '+' : ''}${variationPercent!.toStringAsFixed(1)}%';

    return Card(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(
              variationPercent == null
                  ? Icons.compare_arrows_rounded
                  : isIncrease
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
              color: badgeTextColor,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Comparación de egresos mensuales',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Actual: ${formatMoney(currentExpense)} · Mes anterior: ${formatMoney(previousExpense)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badgeText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: badgeTextColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _DashboardEmptyView extends StatelessWidget {
  const _DashboardEmptyView({
    required this.hasActiveFilter,
    required this.onResetFilters,
  });

  final bool hasActiveFilter;
  final VoidCallback onResetFilters;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        child: Column(
          children: [
            Icon(
              Icons.insert_chart_outlined_rounded,
              size: 52,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              'Sin datos para mostrar',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              hasActiveFilter
                  ? 'No existen movimientos que coincidan con el filtro seleccionado.'
                  : 'Registra ingresos o egresos en tu billetera para visualizar indicadores y gráficas.',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            if (hasActiveFilter) ...[
              const SizedBox(height: 14),
              FilledButton.tonal(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                ),
                onPressed: onResetFilters,
                child: const Text('Limpiar filtros'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DashboardErrorView extends StatelessWidget {
  const _DashboardErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, size: 52, color: scheme.error),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 42),
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
