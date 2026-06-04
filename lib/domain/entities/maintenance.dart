class Maintenance {
  final String id;
  final String vehicleId;
  final String userId;
  final String categoryId;
  final String description;
  final double cost;
  final DateTime date;

  Maintenance({
    required this.id,
    required this.vehicleId,
    required this.userId,
    required this.categoryId,
    required this.description,
    required this.cost,
    required this.date,
  });
}

class MaintenanceCategory {
  final String id;
  final String name;
  final String userId;

  MaintenanceCategory({
    required this.id,
    required this.name,
    required this.userId,
  });
}
