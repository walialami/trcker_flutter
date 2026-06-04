import 'package:tracker_flutter/domain/entities/fuel_entry.dart';

abstract class FuelRepository {
  Stream<List<FuelEntry>> getFuelEntries(String userId, {String? vehicleId});
  Future<void> addFuelEntry(FuelEntry entry);
  Future<void> deleteFuelEntry(String entryId);
}
