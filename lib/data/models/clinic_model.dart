class ClinicModel {
  final int id;
  final String name;
  final String? address;
  final String? country;
  final String? phone;
  final double? gpsLat;
  final double? gpsLng;
  final List<String> openingHours;
  final String? referralCode;
  final String? status;
  final DateTime? updatedAt;
  final DateTime? createdAt;

  ClinicModel({
    required this.id,
    required this.name,
    this.address,
    this.country,
    this.phone,
    this.gpsLat,
    this.gpsLng,
    this.openingHours = const [],
    this.referralCode,
    this.status,
    this.updatedAt,
    this.createdAt,
  });

  factory ClinicModel.fromJson(Map<String, dynamic> json) {
    return ClinicModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      address: json['address'] as String?,
      country: json['country'] as String?,
      phone: json['phone'] as String?,
      gpsLat: (json['gps_lat'] ?? json['gpsLat']) as double?,
      gpsLng: (json['gps_lng'] ?? json['gpsLng']) as double?,
      openingHours: (json['opening_hours'] as List<dynamic>? ?? json['openingHours'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      referralCode: json['referral_code'] as String? ?? json['referralCode'] as String?,
      status: json['status'] as String?,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : (json['updatedAt'] != null
              ? DateTime.parse(json['updatedAt'] as String)
              : null),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : (json['createdAt'] != null
              ? DateTime.parse(json['createdAt'] as String)
              : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (address != null) 'address': address,
      if (country != null) 'country': country,
      if (phone != null) 'phone': phone,
      if (gpsLat != null) 'gps_lat': gpsLat,
      if (gpsLng != null) 'gps_lng': gpsLng,
      'opening_hours': openingHours,
      if (referralCode != null) 'referral_code': referralCode,
      if (status != null) 'status': status,
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  @override
  String toString() => 'ClinicModel(id: $id, name: $name)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClinicModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
