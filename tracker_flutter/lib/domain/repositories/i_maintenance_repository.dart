import '../../data/models/maintenance_model.dart';

abstract class IMaintenanceRepository {
  Stream<List<MaintenanceModel>> getMaintenances(String userId);
  Stream<List<MaintenanceModel>> getMaintenancesByVehicle(
      String vehicleId, String userId);
  Future<void> addMaintenance(MaintenanceModel maintenance);
  Future<void> deleteMaintenance(String id, String userId);
}
