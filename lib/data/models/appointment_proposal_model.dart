/// Modèle de proposition de rendez-vous.
library;

import 'package:equatable/equatable.dart';

import 'summary_models.dart';
//import 'user_model.dart';

/// Statut de la proposition.
enum ProposalStatus {
  pending('PENDING'),
  accepted('ACCEPTED'),
  rescheduled('RESCHEDULED'),
  rejected('REJECTED');

  final String value;
  const ProposalStatus(this.value);

  static ProposalStatus fromString(String? value) {
    return ProposalStatus.values.firstWhere(
          (status) => status.value == value?.toUpperCase(),
      orElse: () => ProposalStatus.pending,
    );
  }
}

/// Modèle de proposition de rendez-vous.
class AppointmentProposalModel extends Equatable {
  final String id;
  final UserSummaryModel? client;
  final AnimalSummaryModel? animal;
  final DateTime proposedDate;
  final String motif;
  final String status;
  final DateTime? newDate;
  final DateTime createdAt;

  const AppointmentProposalModel({
    required this.id,
    this.client,
    this.animal,
    required this.proposedDate,
    required this.motif,
    required this.status,
    this.newDate,
    required this.createdAt,
  });

  factory AppointmentProposalModel.fromJson(Map<String, dynamic> json) {
    return AppointmentProposalModel(
      id: json['id'] as String,
      client: json['client'] != null
          ? UserSummaryModel.fromJson(json['client'] as Map<String, dynamic>)
          : null,
      animal: json['animal'] != null
          ? AnimalSummaryModel.fromJson(json['animal'] as Map<String, dynamic>)
          : null,
      proposedDate: DateTime.parse(json['proposed_date'] as String),
      motif: json['motif'] as String,
      status: json['status'] as String,
      newDate: json['new_date'] != null
          ? DateTime.tryParse(json['new_date'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (client != null) 'client': client!.toJson(),
      if (animal != null) 'animal': animal!.toJson(),
      'proposed_date': proposedDate.toIso8601String(),
      'motif': motif,
      'status': status,
      if (newDate != null) 'new_date': newDate!.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  AppointmentProposalModel copyWith({
    String? id,
    UserSummaryModel? client,
    AnimalSummaryModel? animal,
    DateTime? proposedDate,
    String? motif,
    String? status,
    DateTime? newDate,
    DateTime? createdAt,
  }) {
    return AppointmentProposalModel(
      id: id ?? this.id,
      client: client ?? this.client,
      animal: animal ?? this.animal,
      proposedDate: proposedDate ?? this.proposedDate,
      motif: motif ?? this.motif,
      status: status ?? this.status,
      newDate: newDate ?? this.newDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Statut sous forme d'enum.
  ProposalStatus get proposalStatus => ProposalStatus.fromString(status);

  /// Vérifie si la proposition est en attente.
  bool get isPending => status == 'PENDING';

  @override
  List<Object?> get props =>
      [id, client, animal, proposedDate, motif, status, newDate, createdAt];
}

/// Données pour créer une proposition.
class ProposalFormData extends Equatable {
  final String animalId;
  final String proposedDate;
  final String motif;

  const ProposalFormData({
    required this.animalId,
    required this.proposedDate,
    required this.motif,
  });

  Map<String, dynamic> toJson() {
    return {
      'animal_id': animalId,
      'proposed_date': proposedDate,
      'motif': motif,
    };
  }

  @override
  List<Object?> get props => [animalId, proposedDate, motif];
}

/// Données pour répondre à une proposition.
class ProposalResponseData extends Equatable {
  final String action; // ACCEPT ou RESCHEDULE
  final String? newDate;

  const ProposalResponseData({
    required this.action,
    this.newDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'action': action,
      if (newDate != null) 'new_date': newDate,
    };
  }

  @override
  List<Object?> get props => [action, newDate];
}