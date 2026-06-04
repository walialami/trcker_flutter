import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_flutter/application/notifiers/auth_notifier.dart';
import 'package:tracker_flutter/application/providers/repository_providers.dart';
import 'package:tracker_flutter/domain/entities/vehicle.dart';
import 'package:tracker_flutter/domain/repositories/vehicle_repository.dart';

final vehiclesProvider = StreamProvider<List<Vehicle>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(vehicleRepositoryProvider).getVehicles(user.uid);
});

class VehicleNotifier extends StateNotifier<AsyncValue<void>> {
  final VehicleRepository _repository;
  final String _userId;

  VehicleNotifier(this._repository, this._userId)
      : super(const AsyncValue.data(null));

  Future<void> addVehicle({
    required String name,
    required String brand,
    required String model,
    required String licensePlate,
  }) async {
    state = const AsyncValue.loading();
    try {
      final vehicle = Vehicle(
        id: '', // Firestore will generate
        name: name,
        brand: brand,
        model: model,
        licensePlate: licensePlate,
        userId: _userId,
        createdAt: DateTime.now(),
      );
      await _repository.addVehicle(vehicle);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteVehicle(String vehicleId) async {
    try {
      await _repository.deleteVehicle(vehicleId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final vehicleNotifierProvider =
    StateNotifierProvider<VehicleNotifier, AsyncValue<void>>((ref) {
  final user = ref.watch(authStateProvider).value;
  return VehicleNotifier(
    ref.watch(vehicleRepositoryProvider),
    user?.uid ?? '',
  );
});
