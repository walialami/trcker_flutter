import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tracker_flutter/domain/entities/maintenance.dart';

class MaintenanceModel extends Maintenance {
  MaintenanceModel({
    required super.id,
    required super.vehicleId,
    required super.userId,
    required super.categoryId,
    required super.description,
    required super.cost,
    required super.date,
  });

  factory MaintenanceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MaintenanceModel(
      id: doc.id,
      vehicleId: data['vehicleId'] ?? '',
      userId: data['userId'] ?? '',
      categoryId: data['categoryId'] ?? '',
      description: data['description'] ?? '',
      cost: (data['cost'] as num).toDouble(),
      date: (data['date'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'vehicleId': vehicleId,
      'userId': userId,
      'categoryId': categoryId,
      'description': description,
      'cost': cost,
      'date': Timestamp.fromDate(date),
    };
  }
}

class MaintenanceCategoryModel extends MaintenanceCategory {
  MaintenanceCategoryModel({
    required super.id,
    required super.name,
    required super.userId,
  });

  factory MaintenanceCategoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MaintenanceCategoryModel(
      id: doc.id,
      name: data['name'] ?? '',
      userId: data['userId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'userId': userId,
    };
  }
}
