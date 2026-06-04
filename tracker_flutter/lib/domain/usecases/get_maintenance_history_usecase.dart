import '../../data/models/maintenance_model.dart';

class GetMaintenanceHistoryUseCase {
  List<MaintenanceModel> execute({
    required List<MaintenanceModel> maintenances,
    String? vehicleId,
    DateTime? from,
    DateTime? to,
  }) {
    var filtered = maintenances.where((m) {
      if (vehicleId != null && vehicleId.isNotEmpty && m.vehicleId != vehicleId) {
        return false;
      }
      if (from != null && m.date.isBefore(from)) return false;
      if (to != null && m.date.isAfter(to)) return false;
      return true;
    }).toList();

    filtered.sort((a, b) => b.date.compareTo(a.date));

    return filtered;
  }
}
