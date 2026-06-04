import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tracker_flutter/application/notifiers/auth_notifier.dart';
import 'package:tracker_flutter/application/notifiers/fuel_notifier.dart';
import 'package:tracker_flutter/application/notifiers/maintenance_notifier.dart';
import 'package:tracker_flutter/application/notifiers/vehicle_notifier.dart';
import 'package:tracker_flutter/domain/entities/fuel_entry.dart';
import 'package:tracker_flutter/domain/entities/maintenance.dart';
import 'package:tracker_flutter/domain/entities/vehicle.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesAsync = ref.watch(vehiclesProvider);
    final fuelEntriesAsync = ref.watch(fuelEntriesProvider(null));
    final maintenanceAsync = ref.watch(maintenanceProvider(null));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authNotifierProvider.notifier).signOut(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(vehiclesProvider);
          ref.invalidate(fuelEntriesProvider(null));
          ref.invalidate(maintenanceProvider(null));
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildStatsSection(fuelEntriesAsync, maintenanceAsync),
              const SizedBox(height: 24),
              _buildVehiclesSection(context, vehiclesAsync),
              const SizedBox(height: 24),
              _buildRecentActivity(fuelEntriesAsync, maintenanceAsync),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddMenu(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStatsSection(
    AsyncValue<List<FuelEntry>> fuelAsync,
    AsyncValue<List<Maintenance>> maintenanceAsync,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('Expense Breakdown (All Vehicles)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: fuelAsync.when(
                data: (fuel) => maintenanceAsync.when(
                  data: (maint) {
                    final totalFuel = fuel.fold(0.0, (sum, item) => sum + item.amount);
                    final totalMaint = maint.fold(0.0, (sum, item) => sum + item.cost);
                    final total = totalFuel + totalMaint;

                    if (total == 0) return const Center(child: Text('No data yet'));

                    return PieChart(
                      PieChartData(
                        sections: [
                          PieChartSectionData(
                            color: Colors.blue,
                            value: totalFuel,
                            title: 'Fuel\n${(totalFuel / total * 100).toStringAsFixed(0)}%',
                            radius: 50,
                            titleStyle: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                          PieChartSectionData(
                            color: Colors.orange,
                            value: totalMaint,
                            title: 'Maint\n${(totalMaint / total * 100).toStringAsFixed(0)}%',
                            radius: 50,
                            titleStyle: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ],
                      ),
                    );
                  },
                  loading: () => const CircularProgressIndicator(),
                  error: (_, __) => const Text('Error'),
                ),
                loading: () => const CircularProgressIndicator(),
                error: (_, __) => const Text('Error'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehiclesSection(BuildContext context, AsyncValue<List<Vehicle>> vehiclesAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Your Vehicles', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton(
              onPressed: () => context.go('/add-vehicle'),
              child: const Text('Add Vehicle'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        vehiclesAsync.when(
          data: (vehicles) {
            if (vehicles.isEmpty) return const Text('No vehicles added yet.');
            return SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: vehicles.length,
                itemBuilder: (context, index) {
                  final vehicle = vehicles[index];
                  return Card(
                    margin: const EdgeInsets.only(right: 12),
                    child: Container(
                      width: 160,
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(vehicle.name,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          Text('${vehicle.brand} ${vehicle.model}',
                              style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          const Spacer(),
                          Text(vehicle.licensePlate,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, __) => Text('Error: $e'),
        ),
      ],
    );
  }

  Widget _buildRecentActivity(
    AsyncValue<List<FuelEntry>> fuelAsync,
    AsyncValue<List<Maintenance>> maintenanceAsync,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recent Activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        fuelAsync.when(
          data: (fuel) => maintenanceAsync.when(
            data: (maint) {
              final combined = [
                ...fuel.map((e) => _ActivityItem(
                    title: 'Fuel Entry',
                    subtitle: '${e.liters}L - ${e.amount}\$',
                    date: e.date,
                    icon: Icons.local_gas_station,
                    color: Colors.blue)),
                ...maint.map((e) => _ActivityItem(
                    title: 'Maintenance',
                    subtitle: '${e.description} - ${e.cost}\$',
                    date: e.date,
                    icon: Icons.build,
                    color: Colors.orange)),
              ];
              combined.sort((a, b) => b.date.compareTo(a.date));

              if (combined.isEmpty) return const Text('No recent activity.');

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: combined.length > 5 ? 5 : combined.length,
                itemBuilder: (context, index) {
                  final item = combined[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: item.color.withOpacity(0.1),
                      child: Icon(item.icon, color: item.color),
                    ),
                    title: Text(item.title),
                    subtitle: Text(item.subtitle),
                    trailing: Text(DateFormat('MMM d').format(item.date)),
                  );
                },
              );
            },
            loading: () => const SizedBox(),
            error: (_, __) => const Text('Error'),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const Text('Error'),
        ),
      ],
    );
  }

  void _showAddMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.directions_car),
              title: const Text('Add Vehicle'),
              onTap: () {
                Navigator.pop(context);
                context.go('/add-vehicle');
              },
            ),
            ListTile(
              leading: const Icon(Icons.local_gas_station),
              title: const Text('Add Fuel Entry'),
              onTap: () {
                Navigator.pop(context);
                context.go('/add-fuel');
              },
            ),
            ListTile(
              leading: const Icon(Icons.build),
              title: const Text('Add Maintenance'),
              onTap: () {
                Navigator.pop(context);
                context.go('/add-maintenance');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityItem {
  final String title;
  final String subtitle;
  final DateTime date;
  final IconData icon;
  final Color color;

  _ActivityItem({
    required this.title,
    required this.subtitle,
    required this.date,
    required this.icon,
    required this.color,
  });
}
