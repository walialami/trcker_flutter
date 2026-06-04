import 'package:tracker_flutter/domain/entities/maintenance.dart';

abstract class MaintenanceRepository {
  Stream<List<Maintenance>> getMaintenances(String userId, {String? vehicleId});
  Future<void> addMaintenance(Maintenance maintenance);
  Future<void> deleteMaintenance(String maintenanceId);

  Stream<List<MaintenanceCategory>> getCategories(String userId);
  Future<void> addCategory(MaintenanceCategory category);
}
