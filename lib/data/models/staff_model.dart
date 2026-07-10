class StaffModel {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final String role; // SELLER, SUPERVISOR
  final String status; // ACTIVE, SUSPENDED
  final String? createdAt;
  final String? deletedAt;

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

  String get fullName => '$firstName $lastName'.trim();

  factory StaffModel.fromJson(Map<String, dynamic> json) {
    return StaffModel(
      id: json['id']?.toString() ?? '',
      firstName: json['first_name']?.toString() ??
          json['firstName']?.toString() ??
          '',
      lastName: json['last_name']?.toString() ??
          json['lastName']?.toString() ??
          '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString(),
      role: json['role']?.toString() ?? 'SELLER',
      status: json['status']?.toString() ?? 'ACTIVE',
      createdAt: json['created_at']?.toString() ??
          json['createdAt']?.toString(),
      deletedAt: json['deleted_at']?.toString() ??
          json['deletedAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        if (phone != null) 'phone': phone,
        'role': role,
        'status': status,
        if (createdAt != null) 'created_at': createdAt,
        if (deletedAt != null) 'deleted_at': deletedAt,
      };

  StaffModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? role,
    String? status,
    String? createdAt,
    String? deletedAt,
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
}
