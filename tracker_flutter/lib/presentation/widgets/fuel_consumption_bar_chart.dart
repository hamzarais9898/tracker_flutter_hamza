import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../data/models/fuel_entry_model.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/vehicle_provider.dart';

class FuelConsumptionBarChart extends ConsumerWidget {
  const FuelConsumptionBarChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final byVehicle = ref.watch(fuelConsumptionByVehicleProvider);
    final vehiclesAsync = ref.watch(vehiclesProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (byVehicle.isEmpty) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Text(
            'Aucune donnée de consommation.',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    final vehicles = vehiclesAsync.value ?? [];

    final colors = [
      colorScheme.primary,
      colorScheme.tertiary,
      colorScheme.secondary,
      colorScheme.error,
    ];

    final vehicleIds = byVehicle.keys.toList();

    final maxY = byVehicle.values
        .map((entries) => entries.fold(0.0, (s, e) => s + e.liters))
        .fold(0.0, (a, b) => a > b ? a : b);

    final barGroups = _buildBarGroups(byVehicle, vehicleIds, colors, maxY);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              maxY: maxY > 0 ? maxY * 1.2 : 10,
              barGroups: barGroups,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxY > 0 ? maxY / 4 : 10,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: colorScheme.outlineVariant,
                  strokeWidth: 0.8,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) => Text(
                      '${value.toInt()}L',
                      style: textTheme.bodySmall,
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= vehicleIds.length) {
                        return const SizedBox.shrink();
                      }
                      final id = vehicleIds[idx];
                      final v = vehicles.where((x) => x.id == id).firstOrNull;
                      final label = v != null
                          ? v.brand
                          : 'V${idx + 1}';
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          label,
                          style: textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    },
                  ),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final id = vehicleIds[group.x];
                    final entries = byVehicle[id] ?? [];
                    final totalL =
                        entries.fold(0.0, (s, e) => s + e.liters);
                    final totalAmt =
                        entries.fold(0.0, (s, e) => s + e.amount);
                    final fmt = NumberFormat('#,##0.00', 'fr_FR');
                    return BarTooltipItem(
                      '${fmt.format(totalL)} L\n${fmt.format(totalAmt)} DH',
                      TextStyle(
                        color: colorScheme.onInverseSurface,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: vehicleIds.asMap().entries.map((entry) {
            final idx = entry.key;
            final id = entry.value;
            final v = vehicles.where((x) => x.id == id).firstOrNull;
            final label = v?.displayName ?? 'Véhicule ${idx + 1}';
            final color = colors[idx % colors.length];
            final entries = byVehicle[id] ?? [];
            final totalL = entries.fold(0.0, (s, e) => s + e.liters);
            final fmt = NumberFormat('#,##0.0', 'fr_FR');
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration:
                      BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 4),
                Text(
                  '$label · ${fmt.format(totalL)} L',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  List<BarChartGroupData> _buildBarGroups(
    Map<String, List<FuelEntryModel>> byVehicle,
    List<String> vehicleIds,
    List<Color> colors,
    double maxY,
  ) {
    return vehicleIds.asMap().entries.map((entry) {
      final idx = entry.key;
      final id = entry.value;
      final entries = byVehicle[id] ?? [];
      final totalLiters = entries.fold(0.0, (s, e) => s + e.liters);

      return BarChartGroupData(
        x: idx,
        barRods: [
          BarChartRodData(
            toY: totalLiters,
            color: colors[idx % colors.length],
            width: 22,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: maxY > 0 ? maxY * 1.2 : 10,
              color: const Color(0xFFF1F5F9), // Slate 100
            ),
          ),
        ],
      );
    }).toList();
  }
}
