class FuelEntry {
  final String id;
  final String vehicleId;
  final String userId;
  final double liters;
  final double amount;
  final DateTime date;
  final double pricePerLiter;

  FuelEntry({
    required this.id,
    required this.vehicleId,
    required this.userId,
    required this.liters,
    required this.amount,
    required this.date,
    required this.pricePerLiter,
  });
}
