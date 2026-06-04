class VehicleEntity {
  final String id;
  final String brand;
  final String model;
  final String plateNumber;
  final int year;
  final String userId;

  const VehicleEntity({
    required this.id,
    required this.brand,
    required this.model,
    required this.plateNumber,
    required this.year,
    required this.userId,
  });

  String get displayName => '$brand $model';
}
