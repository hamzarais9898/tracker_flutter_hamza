import 'package:cloud_firestore/cloud_firestore.dart';

class FuelEntryModel {
  final String id;
  final String vehicleId;
  final String vehicleName;
  final double liters;
  final double amount;
  final DateTime date;
  final double mileage;
  final String userId;

  const FuelEntryModel({
    required this.id,
    required this.vehicleId,
    required this.vehicleName,
    required this.liters,
    required this.amount,
    required this.date,
    required this.mileage,
    required this.userId,
  });

  factory FuelEntryModel.fromJson(Map<String, dynamic> json, String id) {
    return FuelEntryModel(
      id: id,
      vehicleId: json['vehicleId'] as String? ?? '',
      vehicleName: json['vehicleName'] as String? ?? '',
      liters: (json['liters'] as num?)?.toDouble() ?? 0.0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      date: json['date'] is Timestamp
          ? (json['date'] as Timestamp).toDate()
          : DateTime.now(),
      mileage: (json['mileage'] as num?)?.toDouble() ?? 0.0,
      userId: json['userId'] as String? ?? '',
    );
  }

  factory FuelEntryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FuelEntryModel.fromJson(data, doc.id);
  }

  Map<String, dynamic> toJson() {
    return {
      'vehicleId': vehicleId,
      'vehicleName': vehicleName,
      'liters': liters,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'mileage': mileage,
      'userId': userId,
    };
  }

  FuelEntryModel copyWith({
    String? id,
    String? vehicleId,
    String? vehicleName,
    double? liters,
    double? amount,
    DateTime? date,
    double? mileage,
    String? userId,
  }) {
    return FuelEntryModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      vehicleName: vehicleName ?? this.vehicleName,
      liters: liters ?? this.liters,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      mileage: mileage ?? this.mileage,
      userId: userId ?? this.userId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FuelEntryModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
