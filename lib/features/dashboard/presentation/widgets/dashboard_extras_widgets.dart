import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_extras.dart';

/// Reto 1: gráfica de líneas del saldo acumulado.
class BalanceLineCard extends StatelessWidget {
  const BalanceLineCard({super.key, required this.points});

  final List<BalancePoint> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Saldo acumulado',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            if (points.isEmpty)
              const SizedBox(
                height: 120,
                child: Center(child: Text('No hay datos para estos filtros.')),
              )
            else
              SizedBox(height: 190, child: _chart(theme.colorScheme)),
          ],
        ),
      ),
    );
  }

  Widget _chart(ColorScheme scheme) {
    final values = points.map((point) => point.balance);
    final lowest = min(0.0, values.reduce(min));
    var highest = max(0.0, values.reduce(max));
    if (highest == lowest) highest = 10;
    final padding = (highest - lowest) * 0.15;
    final single = points.length == 1;
    final labelStyle = TextStyle(fontSize: 9, color: scheme.onSurfaceVariant);

    return LineChart(
      LineChartData(
        minX: single ? -1 : 0,
        maxX: single ? 1 : (points.length - 1).toDouble(),
        minY: lowest < 0 ? lowest - padding : 0,
        maxY: highest + padding,
        gridData: const FlGridData(drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 42,
              minIncluded: false,
              maxIncluded: false,
              getTitlesWidget: (value, meta) =>
                  Text(value.toStringAsFixed(0), style: labelStyle),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              interval: max(1, (points.length / 4).ceil()).toDouble(),
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (value != index || index < 0 || index >= points.length) {
                  return const SizedBox.shrink();
                }
                final day = points[index].day;
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('${day.day}/${day.month}', style: labelStyle),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < points.length; i++)
                FlSpot(i.toDouble(), points[i].balance),
            ],
            color: scheme.primary,
            barWidth: 3,
          ),
        ],
      ),
    );
  }
}

/// Reto 2: variación de egresos frente al mes anterior.
class ExpenseComparisonCard extends StatelessWidget {
  const ExpenseComparisonCard({super.key, required this.comparison});

  final ExpenseComparison comparison;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final variation = comparison.variation;
    final icon = variation == null || variation == 0
        ? Icons.remove_rounded
        : variation > 0
        ? Icons.arrow_upward_rounded
        : Icons.arrow_downward_rounded;

    return Card(
      child: ListTile(
        leading: Icon(icon, color: scheme.primary),
        title: const Text('Egresos vs. mes anterior'),
        subtitle: Text(
          'Actual: ${MoneyFormat.soles(comparison.current)}\n'
          'Anterior: ${MoneyFormat.soles(comparison.previous)}',
        ),
        trailing: Text(
          variation == null
              ? 'Sin base'
              : '${variation.abs().toStringAsFixed(1)} %',
        ),
      ),
    );
  }
}

/// Reto 3: copia el resumen en CSV al portapapeles.
class ExportCsvButton extends StatelessWidget {
  const ExportCsvButton({super.key, required this.totals});

  final List<CategoryTotal> totals;

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: DashboardExtras.toCsv(totals)));
    messenger.showSnackBar(
      const SnackBar(content: Text('CSV copiado al portapapeles')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: totals.isEmpty ? null : () => _copy(context),
      icon: const Icon(Icons.copy_rounded),
      label: const Text('Copiar resumen CSV'),
    );
  }
}
