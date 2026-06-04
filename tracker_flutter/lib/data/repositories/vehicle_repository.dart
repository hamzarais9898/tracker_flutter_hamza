import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/vehicle_model.dart';
import '../../domain/repositories/i_vehicle_repository.dart';

class VehicleRepository implements IVehicleRepository {
  VehicleRepository() : _firestore = FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _col(String userId) {
    return _firestore
        .collection(AppConstants.colUsers)
        .doc(userId)
        .collection(AppConstants.colVehicles);
  }

  @override
  Stream<List<VehicleModel>> getVehicles(String userId) {
    return _col(userId).snapshots().map(
          (snap) => snap.docs
              .map((doc) => VehicleModel.fromFirestore(doc))
              .toList(),
        );
  }

  @override
  Future<void> addVehicle(VehicleModel vehicle) {
    return _col(vehicle.userId).add(vehicle.toJson());
  }

  @override
  Future<void> updateVehicle(VehicleModel vehicle) {
    return _col(vehicle.userId).doc(vehicle.id).update(vehicle.toJson());
  }

  @override
  Future<void> deleteVehicle(String id, String userId) {
    return _col(userId).doc(id).delete();
  }
}
