import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/constants/app_constants.dart';
import '../data/models/fuel_entry_model.dart';
import '../data/models/maintenance_model.dart';
import 'fuel_entry_provider.dart';
import 'maintenance_provider.dart';

final selectedVehicleIdProvider = StateProvider<String?>((ref) => null);

final dateRangeProvider = StateProvider<DateTimeRange?>((ref) => null);

final monthlyExpensesProvider = Provider<Map<String, double>>((ref) {
  final fuelAsync = ref.watch(fuelEntriesProvider);
  final maintAsync = ref.watch(maintenancesProvider);
  final selectedVehicleId = ref.watch(selectedVehicleIdProvider);
  final dateRange = ref.watch(dateRangeProvider);

  final fuelEntries = fuelAsync.value ?? [];
  final maintenances = maintAsync.value ?? [];

  final fmt = DateFormat(AppConstants.monthFormat);
  final Map<String, double> result = {};

  for (final entry in fuelEntries) {
    if (selectedVehicleId != null && entry.vehicleId != selectedVehicleId) {
      continue;
    }
    if (dateRange != null) {
      if (entry.date.isBefore(dateRange.start) ||
          entry.date.isAfter(dateRange.end)) {
        continue;
      }
    }
    final key = fmt.format(entry.date);
    result[key] = (result[key] ?? 0) + entry.amount;
  }

  for (final m in maintenances) {
    if (selectedVehicleId != null && m.vehicleId != selectedVehicleId) {
      continue;
    }
    if (dateRange != null) {
      if (m.date.isBefore(dateRange.start) ||
          m.date.isAfter(dateRange.end)) {
        continue;
      }
    }
    final key = fmt.format(m.date);
    result[key] = (result[key] ?? 0) + m.amount;
  }

  final sorted = Map.fromEntries(
    result.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
  );

  return sorted;
});

final expensesRepartitionProvider = Provider<Map<String, double>>((ref) {
  final fuelAsync = ref.watch(fuelEntriesProvider);
  final maintAsync = ref.watch(maintenancesProvider);
  final selectedVehicleId = ref.watch(selectedVehicleIdProvider);
  final dateRange = ref.watch(dateRangeProvider);

  final fuelEntries = fuelAsync.value ?? [];
  final maintenances = maintAsync.value ?? [];

  double totalFuel = 0;
  double totalMaint = 0;

  for (final entry in fuelEntries) {
    if (selectedVehicleId != null && entry.vehicleId != selectedVehicleId) {
      continue;
    }
    if (dateRange != null) {
      if (entry.date.isBefore(dateRange.start) ||
          entry.date.isAfter(dateRange.end)) {
        continue;
      }
    }
    totalFuel += entry.amount;
  }

  for (final m in maintenances) {
    if (selectedVehicleId != null && m.vehicleId != selectedVehicleId) {
      continue;
    }
    if (dateRange != null) {
      if (m.date.isBefore(dateRange.start) ||
          m.date.isAfter(dateRange.end)) {
        continue;
      }
    }
    totalMaint += m.amount;
  }

  return {
    'gasoil': totalFuel,
    'maintenance': totalMaint,
  };
});

final fuelConsumptionByVehicleProvider =
    Provider<Map<String, List<FuelEntryModel>>>((ref) {
  final fuelAsync = ref.watch(fuelEntriesProvider);
  final dateRange = ref.watch(dateRangeProvider);

  final fuelEntries = fuelAsync.value ?? [];
  final Map<String, List<FuelEntryModel>> result = {};

  for (final entry in fuelEntries) {
    if (dateRange != null) {
      if (entry.date.isBefore(dateRange.start) ||
          entry.date.isAfter(dateRange.end)) {
        continue;
      }
    }
    result.putIfAbsent(entry.vehicleId, () => []).add(entry);
  }

  for (final key in result.keys) {
    result[key]!.sort((a, b) => a.date.compareTo(b.date));
  }

  return result;
});

final filteredMaintenancesProvider = Provider<List<MaintenanceModel>>((ref) {
  final maintAsync = ref.watch(maintenancesProvider);
  final selectedVehicleId = ref.watch(selectedVehicleIdProvider);
  final dateRange = ref.watch(dateRangeProvider);

  final maintenances = maintAsync.value ?? [];

  return maintenances.where((m) {
    if (selectedVehicleId != null &&
        selectedVehicleId.isNotEmpty &&
        m.vehicleId != selectedVehicleId) {
      return false;
    }
    if (dateRange != null) {
      if (m.date.isBefore(dateRange.start) || m.date.isAfter(dateRange.end)) {
        return false;
      }
    }
    return true;
  }).toList();
});
