import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/dashboard_provider.dart';

class ExpensesPieChart extends ConsumerWidget {
  const ExpensesPieChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repartition = ref.watch(expensesRepartitionProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final fmt = NumberFormat('#,##0.00', 'fr_FR');

    final totalFuel = repartition['gasoil'] ?? 0;
    final totalMaint = repartition['maintenance'] ?? 0;
    final total = totalFuel + totalMaint;

    if (total == 0) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Text(
            'Aucune dépense enregistrée.',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    final fuelPct = (totalFuel / total * 100).toStringAsFixed(1);
    final maintPct = (totalMaint / total * 100).toStringAsFixed(1);

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 48,
              sections: [
                PieChartSectionData(
                  value: totalFuel,
                  color: colorScheme.primary,
                  title: '$fuelPct%',
                  radius: 56,
                  titleStyle: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onPrimary,
                  ),
                ),
                PieChartSectionData(
                  value: totalMaint,
                  color: colorScheme.tertiary,
                  title: '$maintPct%',
                  radius: 56,
                  titleStyle: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onTertiary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _Legend(
              color: colorScheme.primary,
              label: 'Gasoil',
              value: '${fmt.format(totalFuel)} DH',
            ),
            _Legend(
              color: colorScheme.tertiary,
              label: 'Maintenance',
              value: '${fmt.format(totalMaint)} DH',
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Total: ${fmt.format(total)} DH',
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: textTheme.bodySmall),
            Text(
              value,
              style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ],
    );
  }
}
