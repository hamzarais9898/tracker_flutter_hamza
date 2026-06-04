import '../../data/models/fuel_entry_model.dart';

class GetFuelConsumptionByVehicleUseCase {
  Map<String, List<FuelEntryModel>> execute({
    required List<FuelEntryModel> fuelEntries,
    DateTime? from,
    DateTime? to,
  }) {
    final Map<String, List<FuelEntryModel>> result = {};

    for (final entry in fuelEntries) {
      if (from != null && entry.date.isBefore(from)) continue;
      if (to != null && entry.date.isAfter(to)) continue;
      result.putIfAbsent(entry.vehicleId, () => []).add(entry);
    }

    for (final key in result.keys) {
      result[key]!.sort((a, b) => a.date.compareTo(b.date));
    }

    return result;
  }
}
