import 'package:cloud_firestore/cloud_firestore.dart';

class VehicleModel {
  final String id;
  final String brand;
  final String model;
  final String plateNumber;
  final int year;
  final String userId;

  const VehicleModel({
    required this.id,
    required this.brand,
    required this.model,
    required this.plateNumber,
    required this.year,
    required this.userId,
  });

  String get displayName => '$brand $model';

  factory VehicleModel.fromJson(Map<String, dynamic> json, String id) {
    return VehicleModel(
      id: id,
      brand: json['brand'] as String? ?? '',
      model: json['model'] as String? ?? '',
      plateNumber: json['plateNumber'] as String? ?? '',
      year: json['year'] as int? ?? DateTime.now().year,
      userId: json['userId'] as String? ?? '',
    );
  }

  factory VehicleModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return VehicleModel.fromJson(data, doc.id);
  }

  Map<String, dynamic> toJson() {
    return {
      'brand': brand,
      'model': model,
      'plateNumber': plateNumber,
      'year': year,
      'userId': userId,
    };
  }

  VehicleModel copyWith({
    String? id,
    String? brand,
    String? model,
    String? plateNumber,
    int? year,
    String? userId,
  }) {
    return VehicleModel(
      id: id ?? this.id,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      plateNumber: plateNumber ?? this.plateNumber,
      year: year ?? this.year,
      userId: userId ?? this.userId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VehicleModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
