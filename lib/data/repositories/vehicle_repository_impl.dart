import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tracker_flutter/data/models/vehicle_model.dart';
import 'package:tracker_flutter/domain/entities/vehicle.dart';
import 'package:tracker_flutter/domain/repositories/vehicle_repository.dart';

class VehicleRepositoryImpl implements VehicleRepository {
  final FirebaseFirestore _firestore;

  VehicleRepositoryImpl(this._firestore);

  CollectionReference get _vehicles => _firestore.collection('vehicles');

  @override
  Stream<List<Vehicle>> getVehicles(String userId) {
    return _vehicles
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => VehicleModel.fromFirestore(doc))
            .toList());
  }

  @override
  Future<void> addVehicle(Vehicle vehicle) {
    final model = VehicleModel(
      id: vehicle.id,
      name: vehicle.name,
      brand: vehicle.brand,
      model: vehicle.model,
      licensePlate: vehicle.licensePlate,
      userId: vehicle.userId,
      createdAt: vehicle.createdAt,
    );
    return _vehicles.add(model.toFirestore());
  }

  @override
  Future<void> updateVehicle(Vehicle vehicle) {
    final model = VehicleModel(
      id: vehicle.id,
      name: vehicle.name,
      brand: vehicle.brand,
      model: vehicle.model,
      licensePlate: vehicle.licensePlate,
      userId: vehicle.userId,
      createdAt: vehicle.createdAt,
    );
    return _vehicles.doc(vehicle.id).update(model.toFirestore());
  }

  @override
  Future<void> deleteVehicle(String vehicleId) {
    return _vehicles.doc(vehicleId).delete();
  }
}
