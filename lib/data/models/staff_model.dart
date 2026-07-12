/// Modèle de membre du staff clinique.
library;

import 'package:equatable/equatable.dart';

/// Statut du staff.
enum StaffStatus {
  active('ACTIVE'),
  suspended('SUSPENDED');

  final String value;
  const StaffStatus(this.value);

  static StaffStatus fromString(String? value) {
    return StaffStatus.values.firstWhere(
          (status) => status.value == value?.toUpperCase(),
      orElse: () => StaffStatus.active,
    );
  }
}

/// Modèle de membre du staff.
class StaffModel extends Equatable {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final String role;
  final String status;
  final DateTime? createdAt;
  final DateTime? deletedAt;

  const StaffModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    required this.role,
    required this.status,
    this.createdAt,
    this.deletedAt,
  });

  factory StaffModel.fromJson(Map<String, dynamic> json) {
    return StaffModel(
      id: json['id'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      role: json['role'] as String,
      status: json['status'] as String,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      deletedAt: json['deleted_at'] != null
          ? DateTime.tryParse(json['deleted_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      if (phone != null) 'phone': phone,
      'role': role,
      'status': status,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (deletedAt != null) 'deleted_at': deletedAt!.toIso8601String(),
    };
  }

  StaffModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? role,
    String? status,
    DateTime? createdAt,
    DateTime? deletedAt,
  }) {
    return StaffModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  /// Nom complet.
  String get fullName => '$firstName $lastName';

  /// Statut sous forme d'enum.
  StaffStatus get staffStatus => StaffStatus.fromString(status);

  /// Vérifie si le membre est actif.
  bool get isActive => status == 'ACTIVE';

  @override
  List<Object?> get props =>
      [id, firstName, lastName, email, phone, role, status, createdAt, deletedAt];
}

/// Données pour inviter un membre du staff.
class StaffInviteData extends Equatable {
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final String role;

  const StaffInviteData({
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    required this.role,
  });

  Map<String, dynamic> toJson() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      if (phone != null) 'phone': phone,
      'role': role,
    };
  }

  @override
  List<Object?> get props => [firstName, lastName, email, phone, role];
}