import 'package:tracker_flutter/domain/entities/vehicle.dart';

abstract class VehicleRepository {
  Stream<List<Vehicle>> getVehicles(String userId);
  Future<void> addVehicle(Vehicle vehicle);
  Future<void> updateVehicle(Vehicle vehicle);
  Future<void> deleteVehicle(String vehicleId);
}
