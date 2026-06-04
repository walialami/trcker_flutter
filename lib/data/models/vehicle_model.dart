import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tracker_flutter/domain/entities/vehicle.dart';

class VehicleModel extends Vehicle {
  VehicleModel({
    required super.id,
    required super.name,
    required super.brand,
    required super.model,
    required super.licensePlate,
    required super.userId,
    required super.createdAt,
  });

  factory VehicleModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return VehicleModel(
      id: doc.id,
      name: data['name'] ?? '',
      brand: data['brand'] ?? '',
      model: data['model'] ?? '',
      licensePlate: data['licensePlate'] ?? '',
      userId: data['userId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'brand': brand,
      'model': model,
      'licensePlate': licensePlate,
      'userId': userId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
