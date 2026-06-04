import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tracker_flutter/data/models/maintenance_model.dart';
import 'package:tracker_flutter/domain/entities/maintenance.dart';
import 'package:tracker_flutter/domain/repositories/maintenance_repository.dart';

class MaintenanceRepositoryImpl implements MaintenanceRepository {
  final FirebaseFirestore _firestore;

  MaintenanceRepositoryImpl(this._firestore);

  CollectionReference get _maintenances =>
      _firestore.collection('maintenances');
  CollectionReference get _categories =>
      _firestore.collection('maintenance_categories');

  @override
  Stream<List<Maintenance>> getMaintenances(String userId,
      {String? vehicleId}) {
    Query query = _maintenances.where('userId', isEqualTo: userId);

    if (vehicleId != null) {
      query = query.where('vehicleId', isEqualTo: vehicleId);
    }

    return query.orderBy('date', descending: true).snapshots().map((snapshot) =>
        snapshot.docs
            .map((doc) => MaintenanceModel.fromFirestore(doc))
            .toList());
  }

  @override
  Future<void> addMaintenance(Maintenance maintenance) {
    final model = MaintenanceModel(
      id: maintenance.id,
      vehicleId: maintenance.vehicleId,
      userId: maintenance.userId,
      categoryId: maintenance.categoryId,
      description: maintenance.description,
      cost: maintenance.cost,
      date: maintenance.date,
    );
    return _maintenances.add(model.toFirestore());
  }

  @override
  Future<void> deleteMaintenance(String maintenanceId) {
    return _maintenances.doc(maintenanceId).delete();
  }

  @override
  Stream<List<MaintenanceCategory>> getCategories(String userId) {
    return _categories.where('userId', isEqualTo: userId).snapshots().map(
        (snapshot) => snapshot.docs
            .map((doc) => MaintenanceCategoryModel.fromFirestore(doc))
            .toList());
  }

  @override
  Future<void> addCategory(MaintenanceCategory category) {
    final model = MaintenanceCategoryModel(
      id: category.id,
      name: category.name,
      userId: category.userId,
    );
    return _categories.add(model.toFirestore());
  }
}
