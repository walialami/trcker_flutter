import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_flutter/application/notifiers/auth_notifier.dart';
import 'package:tracker_flutter/application/providers/repository_providers.dart';
import 'package:tracker_flutter/domain/entities/maintenance.dart';
import 'package:tracker_flutter/domain/repositories/maintenance_repository.dart';

final maintenanceProvider =
    StreamProvider.family<List<Maintenance>, String?>((ref, vehicleId) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref
      .watch(maintenanceRepositoryProvider)
      .getMaintenances(user.uid, vehicleId: vehicleId);
});

final maintenanceCategoriesProvider =
    StreamProvider<List<MaintenanceCategory>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(maintenanceRepositoryProvider).getCategories(user.uid);
});

class MaintenanceNotifier extends StateNotifier<AsyncValue<void>> {
  final MaintenanceRepository _repository;
  final String _userId;

  MaintenanceNotifier(this._repository, this._userId)
      : super(const AsyncValue.data(null));

  Future<void> addMaintenance({
    required String vehicleId,
    required String categoryId,
    required String description,
    required double cost,
    required DateTime date,
  }) async {
    state = const AsyncValue.loading();
    try {
      final maintenance = Maintenance(
        id: '',
        vehicleId: vehicleId,
        userId: _userId,
        categoryId: categoryId,
        description: description,
        cost: cost,
        date: date,
      );
      await _repository.addMaintenance(maintenance);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addCategory(String name) async {
    try {
      final category = MaintenanceCategory(
        id: '',
        name: name,
        userId: _userId,
      );
      await _repository.addCategory(category);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final maintenanceNotifierProvider =
    StateNotifierProvider<MaintenanceNotifier, AsyncValue<void>>((ref) {
  final user = ref.watch(authStateProvider).value;
  return MaintenanceNotifier(
    ref.watch(maintenanceRepositoryProvider),
    user?.uid ?? '',
  );
});
