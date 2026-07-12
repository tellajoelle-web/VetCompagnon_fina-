/// Modèles pour l'onboarding (clinique et fournisseur).
library;

import 'package:equatable/equatable.dart';

/// Données d'onboarding pour une clinique (VET).
class ClinicOnboardingData extends Equatable {
  final String clinicName;
  final String address;
  final String country;
  final String phone;
  final double? gpsLat;
  final double? gpsLng;
  final List<String>? openingHours;

  const ClinicOnboardingData({
    required this.clinicName,
    required this.address,
    required this.country,
    required this.phone,
    this.gpsLat,
    this.gpsLng,
    this.openingHours,
  });

  Map<String, dynamic> toJson() {
    return {
      'clinic_name': clinicName,
      'address': address,
      'country': country,
      'phone': phone,
      if (gpsLat != null) 'gps_lat': gpsLat,
      if (gpsLng != null) 'gps_lng': gpsLng,
      if (openingHours != null) 'opening_hours': openingHours,
    };
  }

  @override
  List<Object?> get props =>
      [clinicName, address, country, phone, gpsLat, gpsLng, openingHours];
}

/// Données d'onboarding pour un fournisseur (SUPPLIER).
class SupplierOnboardingData extends Equatable {
  final String companyName;
  final String country;
  final String? description;
  final String? address;
  final String? coverageRegion;
  final String? phone;

  const SupplierOnboardingData({
    required this.companyName,
    required this.country,
    this.description,
    this.address,
    this.coverageRegion,
    this.phone,
  });

  Map<String, dynamic> toJson() {
    return {
      'company_name': companyName,
      'country': country,
      if (description != null) 'description': description,
      if (address != null) 'address': address,
      if (coverageRegion != null) 'coverage_region': coverageRegion,
      if (phone != null) 'phone': phone,
    };
  }

  @override
  List<Object?> get props =>
      [companyName, country, description, address, coverageRegion, phone];
}

/// Document onboarding (diplôme ou licence professionnelle).
class OnboardingDocumentModel extends Equatable {
  final String id;
  final String type;
  final String fileUrl;
  final DateTime uploadedAt;

  const OnboardingDocumentModel({
    required this.id,
    required this.type,
    required this.fileUrl,
    required this.uploadedAt,
  });

  factory OnboardingDocumentModel.fromJson(Map<String, dynamic> json) {
    return OnboardingDocumentModel(
      id: json['id'] as String,
      type: json['type'] as String,
      fileUrl: json['file_url'] as String,
      uploadedAt: DateTime.parse(json['uploaded_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'file_url': fileUrl,
      'uploaded_at': uploadedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, type, fileUrl, uploadedAt];
}