/// Modèle utilisateur complet.
library;

import 'package:equatable/equatable.dart';

/// Rôles utilisateur.
enum UserRole {
  vet('VET'),
  supervisor('SUPERVISOR'),
  seller('SELLER'),
  supplier('SUPPLIER'),
  client('CLIENT'),
  superAdmin('SUPER_ADMIN');

  final String value;
  const UserRole(this.value);

  static UserRole fromString(String? value) {
    return UserRole.values.firstWhere(
          (role) => role.value == value?.toUpperCase(),
      orElse: () => UserRole.client,
    );
  }
}

/// Modèle utilisateur.
class UserModel extends Equatable {
  final String id;
  final String? firstName;
  final String? lastName;
  final String email;
  final String role;
  final String? phone;
  final String? photoUrl;
  final String? clinicId;
  final String? supplierId;
  final String? accountStatus;
  final bool isEmailVerified;
  final bool isSetupCompleted;
  final bool isPinSet;
  final bool isFictiveUser;
  final String? lastLogin;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserModel({
    required this.id,
    this.firstName,
    this.lastName,
    required this.email,
    required this.role,
    this.phone,
    this.photoUrl,
    this.clinicId,
    this.supplierId,
    this.accountStatus,
    this.isEmailVerified = false,
    this.isSetupCompleted = false,
    this.isPinSet = false,
    this.isFictiveUser = false,
    this.lastLogin,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] ?? '').toString(),
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? 'CLIENT').toString(),
      phone: json['phone'] as String?,
      photoUrl: json['photo_url'] as String?,
      clinicId: json['clinic_id'] as String?,
      supplierId: json['supplier_id'] as String?,
      accountStatus: json['account_status'] as String?,
      isEmailVerified: json['is_email_verified'] as bool? ?? false,
      isSetupCompleted: json['is_setup_completed'] as bool? ?? false,
      isPinSet: json['is_pin_set'] as bool? ?? false,
      isFictiveUser: json['is_fictive_user'] as bool? ?? false,
      lastLogin: json['last_login'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      'email': email,
      'role': role,
      if (phone != null) 'phone': phone,
      if (photoUrl != null) 'photo_url': photoUrl,
      if (clinicId != null) 'clinic_id': clinicId,
      if (supplierId != null) 'supplier_id': supplierId,
      if (accountStatus != null) 'account_status': accountStatus,
      'is_email_verified': isEmailVerified,
      'is_setup_completed': isSetupCompleted,
      'is_pin_set': isPinSet,
      'is_fictive_user': isFictiveUser,
      if (lastLogin != null) 'last_login': lastLogin,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? role,
    String? phone,
    String? photoUrl,
    String? clinicId,
    String? supplierId,
    String? accountStatus,
    bool? isEmailVerified,
    bool? isSetupCompleted,
    bool? isPinSet,
    bool? isFictiveUser,
    String? lastLogin,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      clinicId: clinicId ?? this.clinicId,
      supplierId: supplierId ?? this.supplierId,
      accountStatus: accountStatus ?? this.accountStatus,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isSetupCompleted: isSetupCompleted ?? this.isSetupCompleted,
      isPinSet: isPinSet ?? this.isPinSet,
      isFictiveUser: isFictiveUser ?? this.isFictiveUser,
      lastLogin: lastLogin ?? this.lastLogin,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Nom complet de l'utilisateur.
  String get fullName {
    final parts = <String>[];
    if (firstName != null && firstName!.isNotEmpty) parts.add(firstName!);
    if (lastName != null && lastName!.isNotEmpty) parts.add(lastName!);
    return parts.isNotEmpty ? parts.join(' ') : email;
  }

  /// Rôle sous forme d'enum.
  UserRole get userRole => UserRole.fromString(role);

  bool get isVet => role == 'VET';
  bool get isSupervisor => role == 'SUPERVISOR';
  bool get isSeller => role == 'SELLER';
  bool get isSupplier => role == 'SUPPLIER';
  bool get isClient => role == 'CLIENT';
  bool get isSuperAdmin => role == 'SUPER_ADMIN';

  @override
  List<Object?> get props => [
    id,
    firstName,
    lastName,
    email,
    role,
    phone,
    photoUrl,
    clinicId,
    supplierId,
    accountStatus,
    isEmailVerified,
    isSetupCompleted,
    isPinSet,
    isFictiveUser,
    lastLogin,
    createdAt,
    updatedAt,
  ];
}

/// Modèle utilisateur simplifié (pour les listes).
class UserSummaryModel extends Equatable {
  final String id;
  final String? firstName;
  final String? lastName;
  final String? fullName;
  final String? phone;
  final String? photoUrl;

  const UserSummaryModel({
    required this.id,
    this.firstName,
    this.lastName,
    this.fullName,
    this.phone,
    this.photoUrl,
  });

  factory UserSummaryModel.fromJson(Map<String, dynamic> json) {
    return UserSummaryModel(
      id: (json['id'] ?? '').toString(),
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      fullName: json['full_name'] as String?,
      phone: json['phone'] as String?,
      photoUrl: json['photo_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (photoUrl != null) 'photo_url': photoUrl,
    };
  }

  String get displayName =>
      fullName ??
          [firstName, lastName]
              .where((s) => s != null && s.isNotEmpty)
              .join(' ');

  @override
  List<Object?> get props =>
      [id, firstName, lastName, fullName, phone, photoUrl];
}