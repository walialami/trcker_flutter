import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tracker_flutter/data/models/fuel_entry_model.dart';
import 'package:tracker_flutter/domain/entities/fuel_entry.dart';
import 'package:tracker_flutter/domain/repositories/fuel_repository.dart';

class FuelRepositoryImpl implements FuelRepository {
  final FirebaseFirestore _firestore;

  FuelRepositoryImpl(this._firestore);

  CollectionReference get _fuelEntries => _firestore.collection('fuel_entries');

  @override
  Stream<List<FuelEntry>> getFuelEntries(String userId, {String? vehicleId}) {
    Query query = _fuelEntries.where('userId', isEqualTo: userId);

    if (vehicleId != null) {
      query = query.where('vehicleId', isEqualTo: vehicleId);
    }

    return query.orderBy('date', descending: true).snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => FuelEntryModel.fromFirestore(doc)).toList());
  }

  @override
  Future<void> addFuelEntry(FuelEntry entry) {
    final model = FuelEntryModel(
      id: entry.id,
      vehicleId: entry.vehicleId,
      userId: entry.userId,
      liters: entry.liters,
      amount: entry.amount,
      date: entry.date,
      pricePerLiter: entry.pricePerLiter,
    );
    return _fuelEntries.add(model.toFirestore());
  }

  @override
  Future<void> deleteFuelEntry(String entryId) {
    return _fuelEntries.doc(entryId).delete();
  }
}
