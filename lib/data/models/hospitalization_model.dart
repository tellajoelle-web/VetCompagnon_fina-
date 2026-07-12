/// Modèle d'hospitalisation.
library;

import 'package:equatable/equatable.dart';

import 'summary_models.dart';
//import 'user_model.dart';

/// Statut de l'hospitalisation.
enum HospitalizationStatus {
  admitted('ADMITTED'),
  discharged('DISCHARGED');

  final String value;
  const HospitalizationStatus(this.value);

  static HospitalizationStatus fromString(String? value) {
    return HospitalizationStatus.values.firstWhere(
          (status) => status.value == value?.toUpperCase(),
      orElse: () => HospitalizationStatus.admitted,
    );
  }
}

/// Modèle de log clinique (constantes).
class HospitalizationLogModel extends Equatable {
  final String id;
  final String hospitalizationId;
  final DateTime logDatetime;
  final UserSummaryModel? performedBy;
  final double? weight;
  final double? temperature;
  final int? heartRate;
  final int? respiratoryRate;
  final String? appetite;
  final String? behavior;
  final String? urination;
  final String? defecation;
  final String? treatmentsGiven;
  final String? observations;

  const HospitalizationLogModel({
    required this.id,
    required this.hospitalizationId,
    required this.logDatetime,
    this.performedBy,
    this.weight,
    this.temperature,
    this.heartRate,
    this.respiratoryRate,
    this.appetite,
    this.behavior,
    this.urination,
    this.defecation,
    this.treatmentsGiven,
    this.observations,
  });

  factory HospitalizationLogModel.fromJson(Map<String, dynamic> json) {
    return HospitalizationLogModel(
      id: json['id'] as String,
      hospitalizationId: json['hospitalization_id'] as String,
      logDatetime: DateTime.parse(json['log_datetime'] as String),
      performedBy: json['performed_by'] != null
          ? UserSummaryModel.fromJson(
        json['performed_by'] as Map<String, dynamic>,
      )
          : null,
      weight: (json['weight'] as num?)?.toDouble(),
      temperature: (json['temperature'] as num?)?.toDouble(),
      heartRate: json['heart_rate'] as int?,
      respiratoryRate: json['respiratory_rate'] as int?,
      appetite: json['appetite'] as String?,
      behavior: json['behavior'] as String?,
      urination: json['urination'] as String?,
      defecation: json['defecation'] as String?,
      treatmentsGiven: json['treatments_given'] as String?,
      observations: json['observations'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hospitalization_id': hospitalizationId,
      'log_datetime': logDatetime.toIso8601String(),
      if (performedBy != null) 'performed_by': performedBy!.toJson(),
      if (weight != null) 'weight': weight,
      if (temperature != null) 'temperature': temperature,
      if (heartRate != null) 'heart_rate': heartRate,
      if (respiratoryRate != null) 'respiratory_rate': respiratoryRate,
      if (appetite != null) 'appetite': appetite,
      if (behavior != null) 'behavior': behavior,
      if (urination != null) 'urination': urination,
      if (defecation != null) 'defecation': defecation,
      if (treatmentsGiven != null) 'treatments_given': treatmentsGiven,
      if (observations != null) 'observations': observations,
    };
  }

  @override
  List<Object?> get props => [
    id,
    hospitalizationId,
    logDatetime,
    performedBy,
    weight,
    temperature,
    heartRate,
    respiratoryRate,
    appetite,
    behavior,
    urination,
    defecation,
    treatmentsGiven,
    observations,
  ];
}

/// Modèle d'hospitalisation.
class HospitalizationModel extends Equatable {
  final String id;
  final String? appointmentId;
  final String? animalId;
  final String? clinicId;
  final DateTime admissionDate;
  final String? admissionReason;
  final String? cageNumber;
  final String? responsibleVetId;
  final String status;
  final AnimalSummaryModel? animal;
  final UserSummaryModel? responsibleVet;
  final AppointmentSummaryModel? appointment;
  final List<HospitalizationLogModel> logs;
  final DateTime? dischargeDate;
  final String? dischargeSummary;
  final String? dischargeInstructions;
  final bool isBilled;
  final DateTime createdAt;
  final DateTime updatedAt;

  const HospitalizationModel({
    required this.id,
    this.appointmentId,
    this.animalId,
    this.clinicId,
    required this.admissionDate,
    this.admissionReason,
    this.cageNumber,
    this.responsibleVetId,
    required this.status,
    this.animal,
    this.responsibleVet,
    this.appointment,
    this.logs = const [],
    this.dischargeDate,
    this.dischargeSummary,
    this.dischargeInstructions,
    this.isBilled = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory HospitalizationModel.fromJson(Map<String, dynamic> json) {
    return HospitalizationModel(
      id: json['id'] as String,
      appointmentId: json['appointment_id'] as String?,
      animalId: json['animal_id'] as String?,
      clinicId: json['clinic_id'] as String?,
      admissionDate: DateTime.parse(json['admission_date'] as String),
      admissionReason: json['admission_reason'] as String?,
      cageNumber: json['cage_number'] as String?,
      responsibleVetId: json['responsible_vet_id'] as String?,
      status: json['status'] as String,
      animal: json['animal'] != null
          ? AnimalSummaryModel.fromJson(json['animal'] as Map<String, dynamic>)
          : null,
      responsibleVet: json['responsible_vet'] != null
          ? UserSummaryModel.fromJson(
        json['responsible_vet'] as Map<String, dynamic>,
      )
          : null,
      appointment: json['appointment'] != null
          ? AppointmentSummaryModel.fromJson(
        json['appointment'] as Map<String, dynamic>,
      )
          : null,
      logs: (json['logs'] as List<dynamic>?)
          ?.map(
            (e) =>
            HospitalizationLogModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [],
      dischargeDate: json['discharge_date'] != null
          ? DateTime.tryParse(json['discharge_date'] as String)
          : null,
      dischargeSummary: json['discharge_summary'] as String?,
      dischargeInstructions: json['discharge_instructions'] as String?,
      isBilled: json['is_billed'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (appointmentId != null) 'appointment_id': appointmentId,
      if (animalId != null) 'animal_id': animalId,
      if (clinicId != null) 'clinic_id': clinicId,
      'admission_date': admissionDate.toIso8601String(),
      if (admissionReason != null) 'admission_reason': admissionReason,
      if (cageNumber != null) 'cage_number': cageNumber,
      if (responsibleVetId != null) 'responsible_vet_id': responsibleVetId,
      'status': status,
      if (animal != null) 'animal': animal!.toJson(),
      if (responsibleVet != null) 'responsible_vet': responsibleVet!.toJson(),
      if (appointment != null) 'appointment': appointment!.toJson(),
      'logs': logs.map((e) => e.toJson()).toList(),
      if (dischargeDate != null)
        'discharge_date': dischargeDate!.toIso8601String(),
      if (dischargeSummary != null) 'discharge_summary': dischargeSummary,
      if (dischargeInstructions != null)
        'discharge_instructions': dischargeInstructions,
      'is_billed': isBilled,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  HospitalizationModel copyWith({
    String? id,
    String? appointmentId,
    String? animalId,
    String? clinicId,
    DateTime? admissionDate,
    String? admissionReason,
    String? cageNumber,
    String? responsibleVetId,
    String? status,
    AnimalSummaryModel? animal,
    UserSummaryModel? responsibleVet,
    AppointmentSummaryModel? appointment,
    List<HospitalizationLogModel>? logs,
    DateTime? dischargeDate,
    String? dischargeSummary,
    String? dischargeInstructions,
    bool? isBilled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HospitalizationModel(
      id: id ?? this.id,
      appointmentId: appointmentId ?? this.appointmentId,
      animalId: animalId ?? this.animalId,
      clinicId: clinicId ?? this.clinicId,
      admissionDate: admissionDate ?? this.admissionDate,
      admissionReason: admissionReason ?? this.admissionReason,
      cageNumber: cageNumber ?? this.cageNumber,
      responsibleVetId: responsibleVetId ?? this.responsibleVetId,
      status: status ?? this.status,
      animal: animal ?? this.animal,
      responsibleVet: responsibleVet ?? this.responsibleVet,
      appointment: appointment ?? this.appointment,
      logs: logs ?? this.logs,
      dischargeDate: dischargeDate ?? this.dischargeDate,
      dischargeSummary: dischargeSummary ?? this.dischargeSummary,
      dischargeInstructions:
      dischargeInstructions ?? this.dischargeInstructions,
      isBilled: isBilled ?? this.isBilled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Statut sous forme d'enum.
  HospitalizationStatus get hospitalizationStatus =>
      HospitalizationStatus.fromString(status);

  /// Vérifie si l'hospitalisation est active.
  bool get isAdmitted => status == 'ADMITTED';

  /// Vérifie si l'hospitalisation est terminée.
  bool get isDischarged => status == 'DISCHARGED';

  @override
  List<Object?> get props => [
    id,
    appointmentId,
    animalId,
    clinicId,
    admissionDate,
    admissionReason,
    cageNumber,
    responsibleVetId,
    status,
    animal,
    responsibleVet,
    appointment,
    logs,
    dischargeDate,
    dischargeSummary,
    dischargeInstructions,
    isBilled,
    createdAt,
    updatedAt,
  ];
}

/// Données pour admettre un animal.
class HospitalizationAdmissionData extends Equatable {
  final String admissionReason;
  final String cageNumber;
  final String responsibleVetId;
  final String? admissionDate;

  const HospitalizationAdmissionData({
    required this.admissionReason,
    required this.cageNumber,
    required this.responsibleVetId,
    this.admissionDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'admission_reason': admissionReason,
      'cage_number': cageNumber,
      'responsible_vet_id': responsibleVetId,
      if (admissionDate != null) 'admission_date': admissionDate,
    };
  }

  @override
  List<Object?> get props =>
      [admissionReason, cageNumber, responsibleVetId, admissionDate];
}

/// Données pour enregistrer un log clinique.
class HospitalizationLogData extends Equatable {
  final double? weight;
  final double? temperature;
  final int? heartRate;
  final int? respiratoryRate;
  final String? appetite;
  final String? behavior;
  final String? urination;
  final String? defecation;
  final String? treatmentsGiven;
  final String? observations;

  const HospitalizationLogData({
    this.weight,
    this.temperature,
    this.heartRate,
    this.respiratoryRate,
    this.appetite,
    this.behavior,
    this.urination,
    this.defecation,
    this.treatmentsGiven,
    this.observations,
  });

  Map<String, dynamic> toJson() {
    return {
      if (weight != null) 'weight': weight,
      if (temperature != null) 'temperature': temperature,
      if (heartRate != null) 'heart_rate': heartRate,
      if (respiratoryRate != null) 'respiratory_rate': respiratoryRate,
      if (appetite != null) 'appetite': appetite,
      if (behavior != null) 'behavior': behavior,
      if (urination != null) 'urination': urination,
      if (defecation != null) 'defecation': defecation,
      if (treatmentsGiven != null) 'treatments_given': treatmentsGiven,
      if (observations != null) 'observations': observations,
    };
  }

  @override
  List<Object?> get props => [
    weight,
    temperature,
    heartRate,
    respiratoryRate,
    appetite,
    behavior,
    urination,
    defecation,
    treatmentsGiven,
    observations,
  ];
}

/// Données pour la sortie clinique.
class HospitalizationDischargeData extends Equatable {
  final String status;
  final String dischargeSummary;
  final String dischargeInstructions;

  const HospitalizationDischargeData({
    required this.status,
    required this.dischargeSummary,
    required this.dischargeInstructions,
  });

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'discharge_summary': dischargeSummary,
      'discharge_instructions': dischargeInstructions,
    };
  }

  @override
  List<Object?> get props => [status, dischargeSummary, dischargeInstructions];
}

/// Données pour facturer un séjour.
class HospitalizationBillData extends Equatable {
  final double pricePerNight;
  final double treatmentCharges;
  final String paymentMethod;
  final String? notes;

  const HospitalizationBillData({
    required this.pricePerNight,
    required this.treatmentCharges,
    required this.paymentMethod,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'price_per_night': pricePerNight,
      'treatment_charges': treatmentCharges,
      'payment_method': paymentMethod,
      if (notes != null) 'notes': notes,
    };
  }

  @override
  List<Object?> get props =>
      [pricePerNight, treatmentCharges, paymentMethod, notes];
}