import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_flutter/application/notifiers/auth_notifier.dart';
import 'package:tracker_flutter/application/providers/repository_providers.dart';
import 'package:tracker_flutter/domain/entities/fuel_entry.dart';
import 'package:tracker_flutter/domain/repositories/fuel_repository.dart';

final fuelEntriesProvider =
    StreamProvider.family<List<FuelEntry>, String?>((ref, vehicleId) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref
      .watch(fuelRepositoryProvider)
      .getFuelEntries(user.uid, vehicleId: vehicleId);
});

class FuelNotifier extends StateNotifier<AsyncValue<void>> {
  final FuelRepository _repository;
  final String _userId;

  FuelNotifier(this._repository, this._userId)
      : super(const AsyncValue.data(null));

  Future<void> addFuelEntry({
    required String vehicleId,
    required double liters,
    required double amount,
    required DateTime date,
  }) async {
    state = const AsyncValue.loading();
    try {
      final entry = FuelEntry(
        id: '',
        vehicleId: vehicleId,
        userId: _userId,
        liters: liters,
        amount: amount,
        date: date,
        pricePerLiter: amount / liters,
      );
      await _repository.addFuelEntry(entry);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final fuelNotifierProvider =
    StateNotifierProvider<FuelNotifier, AsyncValue<void>>((ref) {
  final user = ref.watch(authStateProvider).value;
  return FuelNotifier(
    ref.watch(fuelRepositoryProvider),
    user?.uid ?? '',
  );
});
