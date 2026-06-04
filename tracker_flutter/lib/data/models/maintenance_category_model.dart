import 'package:cloud_firestore/cloud_firestore.dart';

class MaintenanceCategoryModel {
  final String id;
  final String name;
  final String userId;

  const MaintenanceCategoryModel({
    required this.id,
    required this.name,
    required this.userId,
  });

  factory MaintenanceCategoryModel.fromJson(
      Map<String, dynamic> json, String id) {
    return MaintenanceCategoryModel(
      id: id,
      name: json['name'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
    );
  }

  factory MaintenanceCategoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MaintenanceCategoryModel.fromJson(data, doc.id);
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'userId': userId,
    };
  }

  MaintenanceCategoryModel copyWith({
    String? id,
    String? name,
    String? userId,
  }) {
    return MaintenanceCategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      userId: userId ?? this.userId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MaintenanceCategoryModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
