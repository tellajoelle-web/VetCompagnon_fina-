import 'package:flutter/material.dart';
import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/config/app_config.dart';

class AppointmentModel {
  final String id;
  final AppointmentAnimal? animal;
  final AppointmentClient? client;
  final AppointmentClinic? clinic;
  final String date;
  final String motif;
  final String type;
  final String status;
  final String? cancelReason;
  final String? createdAt;

  const AppointmentModel({
    required this.id,
    this.animal,
    this.client,
    this.clinic,
    required this.date,
    required this.motif,
    required this.type,
    required this.status,
    this.cancelReason,
    this.createdAt,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['id']?.toString() ?? '',
      animal: json['animal'] != null
          ? AppointmentAnimal.fromJson(json['animal'] as Map<String, dynamic>)
          : null,
      client: json['client'] != null
          ? AppointmentClient.fromJson(json['client'] as Map<String, dynamic>)
          : null,
      clinic: json['clinic'] != null
          ? AppointmentClinic.fromJson(json['clinic'] as Map<String, dynamic>)
          : null,
      date: json['date']?.toString() ?? '',
      motif: json['motif']?.toString() ?? '',
      type: json['type']?.toString() ?? 'CONSULTATION',
      status: json['status']?.toString() ?? 'PENDING',
      cancelReason: json['cancel_reason']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'animal': animal?.toJson(),
      'client': client?.toJson(),
      'clinic': clinic?.toJson(),
      'date': date,
      'motif': motif,
      'type': type,
      'status': status,
      'cancel_reason': cancelReason,
      'created_at': createdAt,
    };
  }

  DateTime? get dateTime => DateTime.tryParse(date);

  String get typeLabel {
    switch (type) {
      case 'CONSULTATION':
        return 'Consultation';
      case 'VACCINATION':
        return 'Vaccination';
      case 'SURGERY':
        return 'Chirurgie';
      case 'EMERGENCY':
        return 'Urgence';
      case 'FOLLOW_UP':
        return 'Suivi';
      case 'GROOMING':
        return 'Toilettage';
      case 'RADIOLOGY':
        return 'Radiologie';
      case 'ANALYSIS':
        return 'Analyse';
      default:
        return 'Autre';
    }
  }

  String get statusLabel {
    switch (status) {
      case 'PENDING':
        return 'En attente';
      case 'CONFIRMED':
        return 'Confirmé';
      case 'IN_PROGRESS':
        return 'En cours';
      case 'COMPLETED':
        return 'Terminé';
      case 'CANCELED':
        return 'Annulé';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'PENDING':
        return AppColors.statusPending;
      case 'CONFIRMED':
        return AppColors.statusActive;
      case 'IN_PROGRESS':
        return AppColors.statusInProgress;
      case 'COMPLETED':
        return AppColors.statusCompleted;
      case 'CANCELED':
        return AppColors.statusCanceled;
      default:
        return Colors.grey;
    }
  }
}

class AppointmentAnimal {
  final String id;
  final String name;
  final String? species;
  final String? breed;
  final String? photoUrl;

  const AppointmentAnimal({
    required this.id,
    required this.name,
    this.species,
    this.breed,
    this.photoUrl,
  });

  factory AppointmentAnimal.fromJson(Map<String, dynamic> json) {
    return AppointmentAnimal(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      species: json['species']?.toString(),
      breed: json['breed']?.toString(),
      photoUrl: json['photo_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'species': species,
      'breed': breed,
      'photo_url': photoUrl,
    };
  }

  String? get displayPhotoUrl {
    if (photoUrl == null || photoUrl!.isEmpty) return null;
    if (photoUrl!.startsWith('http://') || photoUrl!.startsWith('https://')) {
      return photoUrl;
    }
    return '${AppConfig.r2BaseUrl}$photoUrl';
  }
}

class AppointmentClient {
  final String id;
  final String fullName;
  final String phone;
  final String? photoUrl;

  const AppointmentClient({
    required this.id,
    required this.fullName,
    required this.phone,
    this.photoUrl,
  });

  factory AppointmentClient.fromJson(Map<String, dynamic> json) {
    return AppointmentClient(
      id: json['id']?.toString() ?? '',
      fullName: json['full_name']?.toString() ??
          json['fullName']?.toString() ??
          '',
      phone: json['phone']?.toString() ?? '',
      photoUrl: json['photo_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'phone': phone,
      'photo_url': photoUrl,
    };
  }

  String? get displayPhotoUrl {
    if (photoUrl == null || photoUrl!.isEmpty) return null;
    if (photoUrl!.startsWith('http://') || photoUrl!.startsWith('https://')) {
      return photoUrl;
    }
    return '${AppConfig.r2BaseUrl}$photoUrl';
  }
}

class AppointmentClinic {
  final String id;
  final String name;

  const AppointmentClinic({
    required this.id,
    required this.name,
  });

  factory AppointmentClinic.fromJson(Map<String, dynamic> json) {
    return AppointmentClinic(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}
