/// Modèle de clinique vétérinaire.
library;

import 'package:equatable/equatable.dart';

/// Statut de la clinique.
enum ClinicStatus {
  active('ACTIVE'),
  suspended('SUSPENDED'),
  pending('PENDING');

  final String value;
  const ClinicStatus(this.value);

  static ClinicStatus fromString(String? value) {
    return ClinicStatus.values.firstWhere(
          (status) => status.value == value?.toUpperCase(),
      orElse: () => ClinicStatus.active,
    );
  }
}

/// Modèle de clinique.
class ClinicModel extends Equatable {
  final String id;
  final String name;
  final String? address;
  final String? country;
  final String? phone;
  final double? gpsLat;
  final double? gpsLng;
  final List<String>? openingHours;
  final String? referralCode;
  final String? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ClinicModel({
    required this.id,
    required this.name,
    this.address,
    this.country,
    this.phone,
    this.gpsLat,
    this.gpsLng,
    this.openingHours,
    this.referralCode,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory ClinicModel.fromJson(Map<String, dynamic> json) {
    return ClinicModel(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String?,
      country: json['country'] as String?,
      phone: json['phone'] as String?,
      gpsLat: (json['gps_lat'] as num?)?.toDouble(),
      gpsLng: (json['gps_lng'] as num?)?.toDouble(),
      openingHours: (json['opening_hours'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      referralCode: json['referral_code'] as String?,
      status: json['status'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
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
      if (openingHours != null) 'opening_hours': openingHours,
      if (referralCode != null) 'referral_code': referralCode,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  ClinicModel copyWith({
    String? id,
    String? name,
    String? address,
    String? country,
    String? phone,
    double? gpsLat,
    double? gpsLng,
    List<String>? openingHours,
    String? referralCode,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ClinicModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      country: country ?? this.country,
      phone: phone ?? this.phone,
      gpsLat: gpsLat ?? this.gpsLat,
      gpsLng: gpsLng ?? this.gpsLng,
      openingHours: openingHours ?? this.openingHours,
      referralCode: referralCode ?? this.referralCode,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    address,
    country,
    phone,
    gpsLat,
    gpsLng,
    openingHours,
    referralCode,
    status,
    createdAt,
    updatedAt,
  ];
}
