import 'package:flutter/material.dart';
import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/config/app_config.dart';

class AppointmentProposal {
  final String id;
  final ProposalClient? client;
  final ProposalAnimal? animal;
  final String proposedDate;
  final String motif;
  final String status;

  const AppointmentProposal({
    required this.id,
    this.client,
    this.animal,
    required this.proposedDate,
    required this.motif,
    required this.status,
  });

  factory AppointmentProposal.fromJson(Map<String, dynamic> json) {
    return AppointmentProposal(
      id: json['id']?.toString() ?? '',
      client: json['client'] != null
          ? ProposalClient.fromJson(json['client'] as Map<String, dynamic>)
          : null,
      animal: json['animal'] != null
          ? ProposalAnimal.fromJson(json['animal'] as Map<String, dynamic>)
          : null,
      proposedDate: json['proposed_date']?.toString() ??
          json['proposedDate']?.toString() ??
          '',
      motif: json['motif']?.toString() ?? '',
      status: json['status']?.toString() ?? 'PENDING',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client': client?.toJson(),
      'animal': animal?.toJson(),
      'proposed_date': proposedDate,
      'motif': motif,
      'status': status,
    };
  }

  DateTime? get dateTime => DateTime.tryParse(proposedDate);

  String get statusLabel {
    switch (status) {
      case 'PENDING':
        return 'En attente';
      case 'ACCEPTED':
        return 'Accepté';
      case 'RESCHEDULED':
        return 'Reprogrammé';
      case 'REJECTED':
        return 'Refusé';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'PENDING':
        return AppColors.statusPending;
      case 'ACCEPTED':
        return AppColors.statusActive;
      case 'RESCHEDULED':
        return AppColors.statusInProgress;
      case 'REJECTED':
        return AppColors.statusCanceled;
      default:
        return Colors.grey;
    }
  }
}

class ProposalClient {
  final String id;
  final String fullName;
  final String? photoUrl;

  const ProposalClient({
    required this.id,
    required this.fullName,
    this.photoUrl,
  });

  factory ProposalClient.fromJson(Map<String, dynamic> json) {
    return ProposalClient(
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

class ProposalAnimal {
  final String id;
  final String name;
  final String? species;
  final String? photoUrl;

  const ProposalAnimal({
    required this.id,
    required this.name,
    this.species,
    this.photoUrl,
  });

  factory ProposalAnimal.fromJson(Map<String, dynamic> json) {
    return ProposalAnimal(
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
