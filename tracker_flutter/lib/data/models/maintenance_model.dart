import 'package:cloud_firestore/cloud_firestore.dart';

class MaintenanceModel {
  final String id;
  final String vehicleId;
  final String vehicleName;
  final String categoryId;
  final String categoryName;
  final String description;
  final double amount;
  final DateTime date;
  final String userId;

  const MaintenanceModel({
    required this.id,
    required this.vehicleId,
    required this.vehicleName,
    required this.categoryId,
    required this.categoryName,
    required this.description,
    required this.amount,
    required this.date,
    required this.userId,
  });

  factory MaintenanceModel.fromJson(Map<String, dynamic> json, String id) {
    return MaintenanceModel(
      id: id,
      vehicleId: json['vehicleId'] as String? ?? '',
      vehicleName: json['vehicleName'] as String? ?? '',
      categoryId: json['categoryId'] as String? ?? '',
      categoryName: json['categoryName'] as String? ?? '',
      description: json['description'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      date: json['date'] is Timestamp
          ? (json['date'] as Timestamp).toDate()
          : DateTime.now(),
      userId: json['userId'] as String? ?? '',
    );
  }

  factory MaintenanceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MaintenanceModel.fromJson(data, doc.id);
  }

  Map<String, dynamic> toJson() {
    return {
      'vehicleId': vehicleId,
      'vehicleName': vehicleName,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'description': description,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'userId': userId,
    };
  }

  MaintenanceModel copyWith({
    String? id,
    String? vehicleId,
    String? vehicleName,
    String? categoryId,
    String? categoryName,
    String? description,
    double? amount,
    DateTime? date,
    String? userId,
  }) {
    return MaintenanceModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      vehicleName: vehicleName ?? this.vehicleName,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      userId: userId ?? this.userId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MaintenanceModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
