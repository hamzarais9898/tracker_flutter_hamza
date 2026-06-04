import 'package:intl/intl.dart';
import '../../data/models/fuel_entry_model.dart';
import '../../data/models/maintenance_model.dart';
import '../../core/constants/app_constants.dart';

class GetMonthlyExpensesUseCase {
  Map<String, double> execute({
    required List<FuelEntryModel> fuelEntries,
    required List<MaintenanceModel> maintenances,
  }) {
    final Map<String, double> result = {};
    final fmt = DateFormat(AppConstants.monthFormat);

    for (final entry in fuelEntries) {
      final key = fmt.format(entry.date);
      result[key] = (result[key] ?? 0) + entry.amount;
    }

    for (final m in maintenances) {
      final key = fmt.format(m.date);
      result[key] = (result[key] ?? 0) + m.amount;
    }

    final sorted = Map.fromEntries(
      result.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );

    return sorted;
  }
}
