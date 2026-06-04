import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tracker_flutter/domain/entities/fuel_entry.dart';

class FuelEntryModel extends FuelEntry {
  FuelEntryModel({
    required super.id,
    required super.vehicleId,
    required super.userId,
    required super.liters,
    required super.amount,
    required super.date,
    required super.pricePerLiter,
  });

  factory FuelEntryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FuelEntryModel(
      id: doc.id,
      vehicleId: data['vehicleId'] ?? '',
      userId: data['userId'] ?? '',
      liters: (data['liters'] as num).toDouble(),
      amount: (data['amount'] as num).toDouble(),
      date: (data['date'] as Timestamp).toDate(),
      pricePerLiter: (data['pricePerLiter'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'vehicleId': vehicleId,
      'userId': userId,
      'liters': liters,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'pricePerLiter': pricePerLiter,
    };
  }
}
