import 'clinic_model.dart';

enum UserRole {
  vet('VET'),
  supervisor('SUPERVISOR'),
  seller('SELLER'),
  supplier('SUPPLIER'),
  client('CLIENT'),
  superAdmin('SUPER_ADMIN');

  final String value;
  const UserRole(this.value);

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (e) => e.value == value.toUpperCase(),
      orElse: () => UserRole.client,
    );
  }
}

class UserModel {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final String? photoUrl;
  final String role;
  final int? clinicId;
  final int? supplierId;
  final bool isEmailVerified;
  final bool isSetupCompleted;
  final bool isPinSet;
  final String? accountStatus;
  final DateTime? lastLogin;
  final ClinicModel? clinic;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    this.photoUrl,
    required this.role,
    this.clinicId,
    this.supplierId,
    this.isEmailVerified = false,
    this.isSetupCompleted = false,
    this.isPinSet = false,
    this.accountStatus,
    this.lastLogin,
    this.clinic,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      firstName: json['first_name'] as String? ?? json['firstName'] as String? ?? '',
      lastName: json['last_name'] as String? ?? json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      photoUrl: json['photo_url'] as String? ?? json['photoUrl'] as String?,
      role: json['role'] as String? ?? '',
      clinicId: json['clinic_id'] as int? ?? json['clinicId'] as int?,
      supplierId: json['supplier_id'] as int? ?? json['supplierId'] as int?,
      isEmailVerified: json['is_email_verified'] as bool? ?? json['isEmailVerified'] as bool? ?? false,
      isSetupCompleted: json['is_setup_completed'] as bool? ?? json['isSetupCompleted'] as bool? ?? false,
      isPinSet: json['is_pin_set'] as bool? ?? json['isPinSet'] as bool? ?? false,
      accountStatus: json['account_status'] as String? ?? json['accountStatus'] as String?,
      lastLogin: json['last_login'] != null
          ? DateTime.parse(json['last_login'] as String)
          : (json['lastLogin'] != null
              ? DateTime.parse(json['lastLogin'] as String)
              : null),
      clinic: json['clinic'] != null
          ? ClinicModel.fromJson(json['clinic'] as Map<String, dynamic>)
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
      if (photoUrl != null) 'photo_url': photoUrl,
      'role': role,
      if (clinicId != null) 'clinic_id': clinicId,
      if (supplierId != null) 'supplier_id': supplierId,
      'is_email_verified': isEmailVerified,
      'is_setup_completed': isSetupCompleted,
      'is_pin_set': isPinSet,
      if (accountStatus != null) 'account_status': accountStatus,
      if (lastLogin != null) 'last_login': lastLogin!.toIso8601String(),
      if (clinic != null) 'clinic': clinic!.toJson(),
    };
  }

  UserModel copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? photoUrl,
    String? role,
    int? clinicId,
    int? supplierId,
    bool? isEmailVerified,
    bool? isSetupCompleted,
    bool? isPinSet,
    String? accountStatus,
    DateTime? lastLogin,
    ClinicModel? clinic,
    bool clearClinic = false,
  }) {
    return UserModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      clinicId: clinicId ?? this.clinicId,
      supplierId: supplierId ?? this.supplierId,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isSetupCompleted: isSetupCompleted ?? this.isSetupCompleted,
      isPinSet: isPinSet ?? this.isPinSet,
      accountStatus: accountStatus ?? this.accountStatus,
      lastLogin: lastLogin ?? this.lastLogin,
      clinic: clearClinic ? null : (clinic ?? this.clinic),
    );
  }

  String get displayName => '$firstName $lastName'.trim();

  UserRole get userRole => UserRole.fromString(role);

  String get roleEnum => role.toUpperCase();

  bool get isVet => role.toUpperCase() == 'VET';
  bool get isSupervisor => role.toUpperCase() == 'SUPERVISOR';
  bool get isSeller => role.toUpperCase() == 'SELLER';
  bool get isSupplier => role.toUpperCase() == 'SUPPLIER';

  @override
  String toString() => 'UserModel(id: $id, email: $email, role: $role)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
