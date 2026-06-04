import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_flutter/data/repositories/auth_repository_impl.dart';
import 'package:tracker_flutter/data/repositories/fuel_repository_impl.dart';
import 'package:tracker_flutter/data/repositories/maintenance_repository_impl.dart';
import 'package:tracker_flutter/data/repositories/vehicle_repository_impl.dart';
import 'package:tracker_flutter/domain/repositories/auth_repository.dart';
import 'package:tracker_flutter/domain/repositories/fuel_repository.dart';
import 'package:tracker_flutter/domain/repositories/maintenance_repository.dart';
import 'package:tracker_flutter/domain/repositories/vehicle_repository.dart';

// Firebase instances
final firebaseAuthProvider =
    Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);
final firestoreProvider =
    Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

// Repository implementations
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(firebaseAuthProvider));
});

final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  return VehicleRepositoryImpl(ref.watch(firestoreProvider));
});

final fuelRepositoryProvider = Provider<FuelRepository>((ref) {
  return FuelRepositoryImpl(ref.watch(firestoreProvider));
});

final maintenanceRepositoryProvider = Provider<MaintenanceRepository>((ref) {
  return MaintenanceRepositoryImpl(ref.watch(firestoreProvider));
});
