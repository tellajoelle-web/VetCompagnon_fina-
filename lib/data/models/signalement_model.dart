/// Modèle de signalement médical.
library;

import 'package:equatable/equatable.dart';

import 'animal_model.dart';
import 'summary_models.dart';
//import 'user_model.dart';

/// Urgence du signalement.
enum SignalementUrgency {
  normal('NORMAL'),
  urgent('URGENT');

  final String value;
  const SignalementUrgency(this.value);

  static SignalementUrgency fromString(String? value) {
    return SignalementUrgency.values.firstWhere(
          (urgency) => urgency.value == value?.toUpperCase(),
      orElse: () => SignalementUrgency.normal,
    );
  }
}

/// Statut du signalement.
enum SignalementStatus {
  newStatus('NEW'),
  inProgress('IN_PROGRESS'),
  resolved('RESOLVED');

  final String value;
  const SignalementStatus(this.value);

  static SignalementStatus fromString(String? value) {
    return SignalementStatus.values.firstWhere(
          (status) => status.value == value?.toUpperCase(),
      orElse: () => SignalementStatus.newStatus,
    );
  }
}

/// Modèle de signalement.
class SignalementModel extends Equatable {
  final String id;
  final AnimalSummaryModel? animal;
  final UserSummaryModel? client;
  final String description;
  final String urgency;
  final String status;
  final List<String> mediaUrls;
  final AppointmentSummaryModel? appointment;
  final DateTime createdAt;

  const SignalementModel({
    required this.id,
    this.animal,
    this.client,
    required this.description,
    required this.urgency,
    required this.status,
    this.mediaUrls = const [],
    this.appointment,
    required this.createdAt,
  });

  factory SignalementModel.fromJson(Map<String, dynamic> json) {
    return SignalementModel(
      id: json['id'] as String,
      animal: json['animal'] != null
          ? AnimalSummaryModel.fromJson(json['animal'] as Map<String, dynamic>)
          : null,
      client: json['client'] != null
          ? UserSummaryModel.fromJson(json['client'] as Map<String, dynamic>)
          : null,
      description: json['description'] as String,
      urgency: json['urgency'] as String,
      status: json['status'] as String,
      mediaUrls: (json['media_urls'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
          [],
      appointment: json['appointment'] != null
          ? AppointmentSummaryModel.fromJson(
        json['appointment'] as Map<String, dynamic>,
      )
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (animal != null) 'animal': animal!.toJson(),
      if (client != null) 'client': client!.toJson(),
      'description': description,
      'urgency': urgency,
      'status': status,
      'media_urls': mediaUrls,
      if (appointment != null) 'appointment': appointment!.toJson(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  SignalementModel copyWith({
    String? id,
    AnimalSummaryModel? animal,
    UserSummaryModel? client,
    String? description,
    String? urgency,
    String? status,
    List<String>? mediaUrls,
    AppointmentSummaryModel? appointment,
    DateTime? createdAt,
  }) {
    return SignalementModel(
      id: id ?? this.id,
      animal: animal ?? this.animal,
      client: client ?? this.client,
      description: description ?? this.description,
      urgency: urgency ?? this.urgency,
      status: status ?? this.status,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      appointment: appointment ?? this.appointment,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Urgence sous forme d'enum.
  SignalementUrgency get signalementUrgency =>
      SignalementUrgency.fromString(urgency);

  /// Statut sous forme d'enum.
  SignalementStatus get signalementStatus =>
      SignalementStatus.fromString(status);

  /// Vérifie si le signalement est urgent.
  bool get isUrgent => urgency == 'URGENT';

  /// Vérifie si le signalement est nouveau.
  bool get isNew => status == 'NEW';

  @override
  List<Object?> get props => [
    id,
    animal,
    client,
    description,
    urgency,
    status,
    mediaUrls,
    appointment,
    createdAt,
  ];
}

/// Données pour créer un signalement.
class SignalementFormData extends Equatable {
  final String animalId;
  final String description;
  final String urgency;

  const SignalementFormData({
    required this.animalId,
    required this.description,
    required this.urgency,
  });

  Map<String, dynamic> toJson() {
    return {
      'animal_id': animalId,
      'description': description,
      'urgency': urgency,
    };
  }

  @override
  List<Object?> get props => [animalId, description, urgency];
}