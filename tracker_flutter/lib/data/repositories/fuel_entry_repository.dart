import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/fuel_entry_model.dart';
import '../../domain/repositories/i_fuel_entry_repository.dart';

class FuelEntryRepository implements IFuelEntryRepository {
  FuelEntryRepository() : _firestore = FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _col(String userId) {
    return _firestore
        .collection(AppConstants.colUsers)
        .doc(userId)
        .collection(AppConstants.colFuelEntries);
  }

  @override
  Stream<List<FuelEntryModel>> getFuelEntries(String userId) {
    return _col(userId)
        .orderBy(AppConstants.fieldDate, descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => FuelEntryModel.fromFirestore(doc))
              .toList(),
        );
  }

  @override
  Stream<List<FuelEntryModel>> getFuelEntriesByVehicle(
      String vehicleId, String userId) {
    return _col(userId)
        .where(AppConstants.fieldVehicleId, isEqualTo: vehicleId)
        .orderBy(AppConstants.fieldDate, descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => FuelEntryModel.fromFirestore(doc))
              .toList(),
        );
  }

  @override
  Future<void> addFuelEntry(FuelEntryModel entry) {
    return _col(entry.userId).add(entry.toJson());
  }

  @override
  Future<void> deleteFuelEntry(String id, String userId) {
    return _col(userId).doc(id).delete();
  }
}
