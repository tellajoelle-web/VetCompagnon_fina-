import 'package:flutter/material.dart';
import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/config/app_config.dart';

class SignalementModel {
  final String id;
  final SignalementClient? client;
  final SignalementAnimal? animal;
  final String description;
  final String urgency;
  final String status;
  final List<String> mediaUrls;
  final String? createdAt;

  const SignalementModel({
    required this.id,
    this.client,
    this.animal,
    required this.description,
    required this.urgency,
    required this.status,
    required this.mediaUrls,
    this.createdAt,
  });

  factory SignalementModel.fromJson(Map<String, dynamic> json) {
    return SignalementModel(
      id: json['id']?.toString() ?? '',
      client: json['client'] != null
          ? SignalementClient.fromJson(json['client'] as Map<String, dynamic>)
          : null,
      animal: json['animal'] != null
          ? SignalementAnimal.fromJson(json['animal'] as Map<String, dynamic>)
          : null,
      description: json['description']?.toString() ?? '',
      urgency: json['urgency']?.toString() ?? 'NORMAL',
      status: json['status']?.toString() ?? 'NEW',
      mediaUrls: (json['media_urls'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client': client?.toJson(),
      'animal': animal?.toJson(),
      'description': description,
      'urgency': urgency,
      'status': status,
      'media_urls': mediaUrls,
      'created_at': createdAt,
    };
  }

  DateTime? get createdAtDateTime =>
      createdAt == null ? null : DateTime.tryParse(createdAt!);

  List<String> get displayMediaUrls {
    return mediaUrls.map((url) {
      if (url.startsWith('http://') || url.startsWith('https://')) {
        return url;
      }
      return '${AppConfig.r2BaseUrl}$url';
    }).toList();
  }

  String get urgencyLabel {
    switch (urgency) {
      case 'NORMAL':
        return 'Normal';
      case 'URGENT':
        return 'Urgent';
      default:
        return urgency;
    }
  }

  Color get urgencyColor {
    switch (urgency) {
      case 'NORMAL':
        return AppColors.statusActive;
      case 'URGENT':
        return AppColors.statusUrgent;
      default:
        return Colors.grey;
    }
  }

  String get statusLabel {
    switch (status) {
      case 'NEW':
        return 'Nouveau';
      case 'IN_PROGRESS':
        return 'En cours';
      case 'RESOLVED':
        return 'Résolu';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'NEW':
        return AppColors.statusPending;
      case 'IN_PROGRESS':
        return AppColors.statusInProgress;
      case 'RESOLVED':
        return AppColors.statusCompleted;
      default:
        return Colors.grey;
    }
  }
}

class SignalementClient {
  final String id;
  final String fullName;
  final String? photoUrl;

  const SignalementClient({
    required this.id,
    required this.fullName,
    this.photoUrl,
  });

  factory SignalementClient.fromJson(Map<String, dynamic> json) {
    return SignalementClient(
      id: json['id']?.toString() ?? '',
      fullName: json['full_name']?.toString() ??
          json['fullName']?.toString() ??
          '',
      photoUrl: json['photo_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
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

class SignalementAnimal {
  final String id;
  final String name;
  final String? species;
  final String? photoUrl;

  const SignalementAnimal({
    required this.id,
    required this.name,
    this.species,
    this.photoUrl,
  });

  factory SignalementAnimal.fromJson(Map<String, dynamic> json) {
    return SignalementAnimal(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      species: json['species']?.toString(),
      photoUrl: json['photo_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'species': species,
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
