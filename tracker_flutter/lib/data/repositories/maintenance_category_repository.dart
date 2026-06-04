import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/maintenance_category_model.dart';
import '../../domain/repositories/i_maintenance_category_repository.dart';

class MaintenanceCategoryRepository implements IMaintenanceCategoryRepository {
  MaintenanceCategoryRepository() : _firestore = FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _col(String userId) {
    return _firestore
        .collection(AppConstants.colUsers)
        .doc(userId)
        .collection(AppConstants.colMaintenanceCategories);
  }

  @override
  Stream<List<MaintenanceCategoryModel>> getCategories(String userId) {
    return _col(userId).snapshots().map(
          (snap) => snap.docs
              .map((doc) => MaintenanceCategoryModel.fromFirestore(doc))
              .toList(),
        );
  }

  @override
  Future<String> addCategoryAndGetId(MaintenanceCategoryModel category) async {
    final ref = await _col(category.userId).add(category.toJson());
    return ref.id;
  }

  @override
  Future<void> deleteCategory(String id, String userId) {
    return _col(userId).doc(id).delete();
  }
}
