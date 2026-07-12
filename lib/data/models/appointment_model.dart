/// Modèle de rendez-vous.
library;

import 'package:equatable/equatable.dart';

import 'animal_model.dart';
import 'clinic_model.dart';
import 'summary_models.dart';
//import 'user_model.dart';

/// Type de rendez-vous.
enum AppointmentType {
  consultation('CONSULTATION'),
  vaccination('VACCINATION'),
  surgery('SURGERY'),
  emergency('EMERGENCY'),
  followUp('FOLLOW_UP'),
  grooming('GROOMING'),
  radiology('RADIOLOGY'),
  analysis('ANALYSIS'),
  other('OTHER');

  final String value;
  const AppointmentType(this.value);

  static AppointmentType fromString(String? value) {
    return AppointmentType.values.firstWhere(
          (type) => type.value == value?.toUpperCase(),
      orElse: () => AppointmentType.consultation,
    );
  }
}

/// Statut du rendez-vous.
enum AppointmentStatus {
  pending('PENDING'),
  confirmed('CONFIRMED'),
  inProgress('IN_PROGRESS'),
  completed('COMPLETED'),
  canceled('CANCELED');

  final String value;
  const AppointmentStatus(this.value);

  static AppointmentStatus fromString(String? value) {
    return AppointmentStatus.values.firstWhere(
          (status) => status.value == value?.toUpperCase(),
      orElse: () => AppointmentStatus.pending,
    );
  }
}

/// Modèle de rendez-vous.
class AppointmentModel extends Equatable {
  final String id;
  final AnimalSummaryModel? animal;
  final UserSummaryModel? client;
  final ClinicSummaryModel? clinic;
  final SignalementSummaryModel? signalement;
  final DateTime date;
  final String motif;
  final String type;
  final String status;
  final String? cancelReason;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime createdAt;

  const AppointmentModel({
    required this.id,
    this.animal,
    this.client,
    this.clinic,
    this.signalement,
    required this.date,
    required this.motif,
    required this.type,
    required this.status,
    this.cancelReason,
    this.startedAt,
    this.completedAt,
    required this.createdAt,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['id'] as String,
      animal: json['animal'] != null
          ? AnimalSummaryModel.fromJson(json['animal'] as Map<String, dynamic>)
          : null,
      client: json['client'] != null
          ? UserSummaryModel.fromJson(json['client'] as Map<String, dynamic>)
          : null,
      clinic: json['clinic'] != null
          ? ClinicSummaryModel.fromJson(json['clinic'] as Map<String, dynamic>)
          : null,
      signalement: json['signalement'] != null
          ? SignalementSummaryModel.fromJson(
        json['signalement'] as Map<String, dynamic>,
      )
          : null,
      date: DateTime.parse(json['date'] as String),
      motif: json['motif'] as String,
      type: json['type'] as String,
      status: json['status'] as String,
      cancelReason: json['cancel_reason'] as String?,
      startedAt: json['started_at'] != null
          ? DateTime.tryParse(json['started_at'] as String)
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.tryParse(json['completed_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (animal != null) 'animal': animal!.toJson(),
      if (client != null) 'client': client!.toJson(),
      if (clinic != null) 'clinic': clinic!.toJson(),
      if (signalement != null) 'signalement': signalement!.toJson(),
      'date': date.toIso8601String(),
      'motif': motif,
      'type': type,
      'status': status,
      if (cancelReason != null) 'cancel_reason': cancelReason,
      if (startedAt != null) 'started_at': startedAt!.toIso8601String(),
      if (completedAt != null) 'completed_at': completedAt!.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  AppointmentModel copyWith({
    String? id,
    AnimalSummaryModel? animal,
    UserSummaryModel? client,
    ClinicSummaryModel? clinic,
    SignalementSummaryModel? signalement,
    DateTime? date,
    String? motif,
    String? type,
    String? status,
    String? cancelReason,
    DateTime? startedAt,
    DateTime? completedAt,
    DateTime? createdAt,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      animal: animal ?? this.animal,
      client: client ?? this.client,
      clinic: clinic ?? this.clinic,
      signalement: signalement ?? this.signalement,
      date: date ?? this.date,
      motif: motif ?? this.motif,
      type: type ?? this.type,
      status: status ?? this.status,
      cancelReason: cancelReason ?? this.cancelReason,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Type sous forme d'enum.
  AppointmentType get appointmentType => AppointmentType.fromString(type);

  /// Statut sous forme d'enum.
  AppointmentStatus get appointmentStatus =>
      AppointmentStatus.fromString(status);

  /// Vérifie si le RDV est confirmé.
  bool get isConfirmed => status == 'CONFIRMED';

  /// Vérifie si le RDV est en cours.
  bool get isInProgress => status == 'IN_PROGRESS';

  /// Vérifie si le RDV est terminé.
  bool get isCompleted => status == 'COMPLETED';

  /// Vérifie si le RDV est annulé.
  bool get isCanceled => status == 'CANCELED';

  @override
  List<Object?> get props => [
    id,
    animal,
    client,
    clinic,
    signalement,
    date,
    motif,
    type,
    status,
    cancelReason,
    startedAt,
    completedAt,
    createdAt,
  ];
}
/// Données pour créer un rendez-vous.
class AppointmentFormData extends Equatable {
  final String animalId;
  final String date;
  final String motif;
  final String type;
  final String? signalementId;

  const AppointmentFormData({
    required this.animalId,
    required this.date,
    required this.motif,
    required this.type,
    this.signalementId,
  });

  Map<String, dynamic> toJson() {
    return {
      'animal_id': animalId,
      'date': date,
      'motif': motif,
      'type': type,
      if (signalementId != null) 'signalement_id': signalementId,
    };
  }

  @override
  List<Object?> get props => [animalId, date, motif, type, signalementId];
}

/// Données pour modifier un rendez-vous.
class AppointmentUpdateData extends Equatable {
  final String? date;
  final String? motif;
  final String? type;

  const AppointmentUpdateData({
    this.date,
    this.motif,
    this.type,
  });

  Map<String, dynamic> toJson() {
    return {
      if (date != null) 'date': date,
      if (motif != null) 'motif': motif,
      if (type != null) 'type': type,
    };
  }

  @override
  List<Object?> get props => [date, motif, type];
}

/// Mes rendez-vous (CLIENT) - à venir et passés.
class MyAppointmentsModel extends Equatable {
  final List<AppointmentModel> upcoming;
  final List<AppointmentModel> past;

  const MyAppointmentsModel({
    required this.upcoming,
    required this.past,
  });

  factory MyAppointmentsModel.fromJson(Map<String, dynamic> json) {
    return MyAppointmentsModel(
      upcoming: (json['upcoming'] as List<dynamic>)
          .map((e) => AppointmentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      past: (json['past'] as List<dynamic>)
          .map((e) => AppointmentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [upcoming, past];
}