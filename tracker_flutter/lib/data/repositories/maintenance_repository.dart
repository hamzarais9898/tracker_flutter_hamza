import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/maintenance_model.dart';
import '../../domain/repositories/i_maintenance_repository.dart';

class MaintenanceRepository implements IMaintenanceRepository {
  MaintenanceRepository() : _firestore = FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _col(String userId) {
    return _firestore
        .collection(AppConstants.colUsers)
        .doc(userId)
        .collection(AppConstants.colMaintenances);
  }

  @override
  Stream<List<MaintenanceModel>> getMaintenances(String userId) {
    return _col(userId)
        .orderBy(AppConstants.fieldDate, descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => MaintenanceModel.fromFirestore(doc))
              .toList(),
        );
  }

  @override
  Stream<List<MaintenanceModel>> getMaintenancesByVehicle(
      String vehicleId, String userId) {
    return _col(userId)
        .where(AppConstants.fieldVehicleId, isEqualTo: vehicleId)
        .orderBy(AppConstants.fieldDate, descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => MaintenanceModel.fromFirestore(doc))
              .toList(),
        );
  }

  @override
  Future<void> addMaintenance(MaintenanceModel maintenance) {
    return _col(maintenance.userId).add(maintenance.toJson());
  }

  @override
  Future<void> deleteMaintenance(String id, String userId) {
    return _col(userId).doc(id).delete();
  }
}
