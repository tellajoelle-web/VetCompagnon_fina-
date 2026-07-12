/// Modèles pour les dossiers médicaux et actes médicaux.
///
/// Architecture modulaire :
/// - MedicalAct (acte médical : consultation, vaccination, etc.)
/// - MedicalReport (rapport général : poids, température, notes)
/// - Rapports spécialisés (ConsultationReport, VaccinationReport, etc.)
/// - Prescription / PrescribedMedication
library;

import 'package:equatable/equatable.dart';

import 'animal_model.dart';
import 'appointment_model.dart';
import 'summary_models.dart';
//import 'user_model.dart';
import 'weight_record_model.dart';

// =============================================================================
// Enums
// =============================================================================

/// Type d'acte médical.
enum MedicalActType {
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
  const MedicalActType(this.value);

  static MedicalActType fromString(String? value) {
    return MedicalActType.values.firstWhere(
          (type) => type.value == value?.toUpperCase(),
      orElse: () => MedicalActType.consultation,
    );
  }
}

/// Statut d'un acte médical.
enum MedicalActStatus {
  inProgress('IN_PROGRESS'),
  completed('COMPLETED');

  final String value;
  const MedicalActStatus(this.value);

  static MedicalActStatus fromString(String? value) {
    return MedicalActStatus.values.firstWhere(
          (status) => status.value == value?.toUpperCase(),
      orElse: () => MedicalActStatus.inProgress,
    );
  }
}

// =============================================================================
// Modèles de base
// =============================================================================

/// Pièce jointe d'un rapport médical.
class MedicalAttachmentModel extends Equatable {
  final String id;
  final String fileName;
  final String filePath;
  final String fileType;
  final int? fileSizeKb;
  final String? uploadedBy;

  const MedicalAttachmentModel({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.fileType,
    this.fileSizeKb,
    this.uploadedBy,
  });

  factory MedicalAttachmentModel.fromJson(Map<String, dynamic> json) {
    return MedicalAttachmentModel(
      id: json['id'] as String,
      fileName: json['file_name'] as String,
      filePath: json['file_path'] as String,
      fileType: json['file_type'] as String,
      fileSizeKb: json['file_size_kb'] as int?,
      uploadedBy: json['uploaded_by'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'file_name': fileName,
      'file_path': filePath,
      'file_type': fileType,
      if (fileSizeKb != null) 'file_size_kb': fileSizeKb,
      if (uploadedBy != null) 'uploaded_by': uploadedBy,
    };
  }

  @override
  List<Object?> get props =>
      [id, fileName, filePath, fileType, fileSizeKb, uploadedBy];
}

/// Médicament prescrit.
class PrescribedMedicationModel extends Equatable {
  final String id;
  final String medicationName;
  final String? dosage;
  final String? frequency;
  final String? route;
  final String? duration;
  final String? specialInstructions;
  final DateTime? date;

  const PrescribedMedicationModel({
    required this.id,
    required this.medicationName,
    this.dosage,
    this.frequency,
    this.route,
    this.duration,
    this.specialInstructions,
    this.date,
  });

  factory PrescribedMedicationModel.fromJson(Map<String, dynamic> json) {
    return PrescribedMedicationModel(
      id: json['id'] as String,
      medicationName: json['medication_name'] as String? ??
          json['medication'] as String? ??
          '',
      dosage: json['dosage'] as String?,
      frequency: json['frequency'] as String?,
      route: json['route'] as String?,
      duration: json['duration'] as String?,
      specialInstructions: json['special_instructions'] as String? ??
          json['instructions'] as String?,
      date: json['date'] != null ? DateTime.tryParse(json['date'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'medication_name': medicationName,
      if (dosage != null) 'dosage': dosage,
      if (frequency != null) 'frequency': frequency,
      if (route != null) 'route': route,
      if (duration != null) 'duration': duration,
      if (specialInstructions != null)
        'special_instructions': specialInstructions,
      if (date != null) 'date': date!.toIso8601String(),
    };
  }

  @override
  List<Object?> get props =>
      [id, medicationName, dosage, frequency, route, duration, specialInstructions, date];
}

/// Ordonnance.
class PrescriptionModel extends Equatable {
  final String id;
  final String prescriptionNumber;
  final DateTime? issuedAt;
  final int? durationDays;
  final bool delivered;
  final String? issuedBy;
  final List<PrescribedMedicationModel> medications;

  const PrescriptionModel({
    required this.id,
    required this.prescriptionNumber,
    this.issuedAt,
    this.durationDays,
    this.delivered = false,
    this.issuedBy,
    this.medications = const [],
  });

  factory PrescriptionModel.fromJson(Map<String, dynamic> json) {
    return PrescriptionModel(
      id: json['id'] as String,
      prescriptionNumber: json['prescription_number'] as String,
      issuedAt: json['issued_at'] != null
          ? DateTime.tryParse(json['issued_at'] as String)
          : null,
      durationDays: json['duration_days'] as int?,
      delivered: json['delivered'] as bool? ?? false,
      issuedBy: json['issued_by'] as String?,
      medications: (json['medications'] as List<dynamic>?)
          ?.map(
            (e) => PrescribedMedicationModel.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'prescription_number': prescriptionNumber,
      if (issuedAt != null) 'issued_at': issuedAt!.toIso8601String(),
      if (durationDays != null) 'duration_days': durationDays,
      'delivered': delivered,
      if (issuedBy != null) 'issued_by': issuedBy,
      'medications': medications.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props =>
      [id, prescriptionNumber, issuedAt, durationDays, delivered, issuedBy, medications];
}

/// Rapport médical général (tronc commun).
class MedicalReportModel extends Equatable {
  final String id;
  final double? weight;
  final double? temperature;
  final String? notes;
  final DateTime? validatedAt;
  final UserSummaryModel? validatedBy;
  final Map<String, dynamic>? details;
  final List<MedicalAttachmentModel> attachments;

  const MedicalReportModel({
    required this.id,
    this.weight,
    this.temperature,
    this.notes,
    this.validatedAt,
    this.validatedBy,
    this.details,
    this.attachments = const [],
  });

  factory MedicalReportModel.fromJson(Map<String, dynamic> json) {
    return MedicalReportModel(
      id: json['id'] as String,
      weight: (json['weight'] as num?)?.toDouble(),
      temperature: (json['temperature'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
      validatedAt: json['validated_at'] != null
          ? DateTime.tryParse(json['validated_at'] as String)
          : null,
      validatedBy: json['validated_by'] != null
          ? UserSummaryModel.fromJson(
        json['validated_by'] as Map<String, dynamic>,
      )
          : null,
      details: json['details'] as Map<String, dynamic>?,
      attachments: (json['attachments'] as List<dynamic>?)
          ?.map(
            (e) =>
            MedicalAttachmentModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (weight != null) 'weight': weight,
      if (temperature != null) 'temperature': temperature,
      if (notes != null) 'notes': notes,
      if (validatedAt != null) 'validated_at': validatedAt!.toIso8601String(),
      if (validatedBy != null) 'validated_by': validatedBy!.toJson(),
      if (details != null) 'details': details,
      'attachments': attachments.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props =>
      [id, weight, temperature, notes, validatedAt, validatedBy, details, attachments];
}

/// Acte médical complet.
class MedicalActModel extends Equatable {
  final String id;
  final String actType;
  final int? sequenceOrder;
  final String status;
  final double? billingPrice;
  final double? billingTaxRate;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final UserSummaryModel? performedBy;
  final MedicalReportModel? medicalReport;

  const MedicalActModel({
    required this.id,
    required this.actType,
    this.sequenceOrder,
    required this.status,
    this.billingPrice,
    this.billingTaxRate,
    this.startedAt,
    this.endedAt,
    this.performedBy,
    this.medicalReport,
  });

  factory MedicalActModel.fromJson(Map<String, dynamic> json) {
    return MedicalActModel(
      id: json['id'] as String,
      actType: json['act_type'] as String? ?? json['type'] as String? ?? '',
      sequenceOrder: json['sequence_order'] as int?,
      status: json['status'] as String? ?? 'IN_PROGRESS',
      billingPrice: (json['billing_price'] as num?)?.toDouble(),
      billingTaxRate: (json['billing_tax_rate'] as num?)?.toDouble(),
      startedAt: json['started_at'] != null
          ? DateTime.tryParse(json['started_at'] as String)
          : null,
      endedAt: json['ended_at'] != null
          ? DateTime.tryParse(json['ended_at'] as String)
          : null,
      performedBy: json['performed_by'] != null
          ? UserSummaryModel.fromJson(
        json['performed_by'] as Map<String, dynamic>,
      )
          : null,
      medicalReport: json['medical_report'] != null
          ? MedicalReportModel.fromJson(
        json['medical_report'] as Map<String, dynamic>,
      )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'act_type': actType,
      if (sequenceOrder != null) 'sequence_order': sequenceOrder,
      'status': status,
      if (billingPrice != null) 'billing_price': billingPrice,
      if (billingTaxRate != null) 'billing_tax_rate': billingTaxRate,
      if (startedAt != null) 'started_at': startedAt!.toIso8601String(),
      if (endedAt != null) 'ended_at': endedAt!.toIso8601String(),
      if (performedBy != null) 'performed_by': performedBy!.toJson(),
      if (medicalReport != null) 'medical_report': medicalReport!.toJson(),
    };
  }

  MedicalActModel copyWith({
    String? id,
    String? actType,
    int? sequenceOrder,
    String? status,
    double? billingPrice,
    double? billingTaxRate,
    DateTime? startedAt,
    DateTime? endedAt,
    UserSummaryModel? performedBy,
    MedicalReportModel? medicalReport,
  }) {
    return MedicalActModel(
      id: id ?? this.id,
      actType: actType ?? this.actType,
      sequenceOrder: sequenceOrder ?? this.sequenceOrder,
      status: status ?? this.status,
      billingPrice: billingPrice ?? this.billingPrice,
      billingTaxRate: billingTaxRate ?? this.billingTaxRate,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      performedBy: performedBy ?? this.performedBy,
      medicalReport: medicalReport ?? this.medicalReport,
    );
  }

  MedicalActType get actTypeEnum => MedicalActType.fromString(actType);
  MedicalActStatus get statusEnum => MedicalActStatus.fromString(status);

  bool get isInProgress => status == 'IN_PROGRESS';
  bool get isCompleted => status == 'COMPLETED';

  @override
  List<Object?> get props => [
    id,
    actType,
    sequenceOrder,
    status,
    billingPrice,
    billingTaxRate,
    startedAt,
    endedAt,
    performedBy,
    medicalReport,
  ];
}

/// Résumé d'un acte médical (pour listes).
class MedicalActSummaryModel extends Equatable {
  final String id;
  final String actType;
  final String status;
  final String? medicalReportId;

  const MedicalActSummaryModel({
    required this.id,
    required this.actType,
    required this.status,
    this.medicalReportId,
  });

  factory MedicalActSummaryModel.fromJson(Map<String, dynamic> json) {
    return MedicalActSummaryModel(
      id: json['id'] as String,
      actType: json['act_type'] as String,
      status: json['status'] as String,
      medicalReportId: json['medical_report_id'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, actType, status, medicalReportId];
}

/// Résumé d'une visite médicale (appointment + actes + ordonnances).
class AppointmentSummaryFullModel extends Equatable {
  final AppointmentModel appointment;
  final List<MedicalActModel> medicalActs;
  final List<PrescriptionModel> prescriptions;

  const AppointmentSummaryFullModel({
    required this.appointment,
    required this.medicalActs,
    required this.prescriptions,
  });

  factory AppointmentSummaryFullModel.fromJson(Map<String, dynamic> json) {
    return AppointmentSummaryFullModel(
      appointment: AppointmentModel.fromJson(
        json['appointment'] as Map<String, dynamic>,
      ),
      medicalActs: (json['medical_acts'] as List<dynamic>)
          .map((e) => MedicalActModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      prescriptions: (json['prescriptions'] as List<dynamic>?)
          ?.map(
            (e) => PrescriptionModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [],
    );
  }

  @override
  List<Object?> get props => [appointment, medicalActs, prescriptions];
}

/// Dossier médical complet d'un animal.
class MedicalRecordModel extends Equatable {
  final AnimalModel animal;
  final List<AppointmentModel> appointments;
  final List<WeightRecordModel> weightRecords;
  final MedicalRecordStatsModel stats;

  const MedicalRecordModel({
    required this.animal,
    required this.appointments,
    required this.weightRecords,
    required this.stats,
  });

  factory MedicalRecordModel.fromJson(Map<String, dynamic> json) {
    return MedicalRecordModel(
      animal: AnimalModel.fromJson(json['animal'] as Map<String, dynamic>),
      appointments: (json['appointments'] as List<dynamic>? ??
          json['consultations'] as List<dynamic>? ??
          [])
          .map((e) => AppointmentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      weightRecords: (json['weight_records'] as List<dynamic>?)
          ?.map(
            (e) => WeightRecordModel.fromJson(e as Map<String, dynamic>),
      )
          .toList() ??
          [],
      stats: MedicalRecordStatsModel.fromJson(
        json['stats'] as Map<String, dynamic>,
      ),
    );
  }

  @override
  List<Object?> get props =>
      [animal, appointments, weightRecords, stats];
}

/// Statistiques du dossier médical.
class MedicalRecordStatsModel extends Equatable {
  final int totalAppointments;
  final DateTime? lastAppointmentAt;
  final double? currentWeight;

  const MedicalRecordStatsModel({
    this.totalAppointments = 0,
    this.lastAppointmentAt,
    this.currentWeight,
  });

  factory MedicalRecordStatsModel.fromJson(Map<String, dynamic> json) {
    return MedicalRecordStatsModel(
      totalAppointments:
      (json['total_appointments'] as int?) ??
          (json['total_consultations'] as int?) ??
          0,
      lastAppointmentAt: json['last_appointment_at'] != null
          ? DateTime.tryParse(json['last_appointment_at'] as String)
          : json['last_consultation_at'] != null
          ? DateTime.tryParse(json['last_consultation_at'] as String)
          : null,
      currentWeight: (json['current_weight'] as num?)?.toDouble(),
    );
  }

  @override
  List<Object?> get props =>
      [totalAppointments, lastAppointmentAt, currentWeight];
}

// =============================================================================
// Form Data pour les rapports
// =============================================================================

/// Données pour enregistrer un rapport d'acte médical.
class MedicalActReportFormData extends Equatable {
  final double? weight;
  final double? temperature;
  final String? notes;
  final double? billingPrice;
  final double? billingTaxRate;
  final Map<String, dynamic> reportData;
  final String? nextVaccinationDatetime;
  final List<int>? reminderHours;

  const MedicalActReportFormData({
    this.weight,
    this.temperature,
    this.notes,
    this.billingPrice,
    this.billingTaxRate,
    required this.reportData,
    this.nextVaccinationDatetime,
    this.reminderHours,
  });

  Map<String, dynamic> toJson() {
    return {
      if (weight != null) 'weight': weight,
      if (temperature != null) 'temperature': temperature,
      if (notes != null) 'notes': notes,
      if (billingPrice != null) 'billing_price': billingPrice,
      if (billingTaxRate != null) 'billing_tax_rate': billingTaxRate,
      'report_data': reportData,
      if (nextVaccinationDatetime != null)
        'next_vaccination_datetime': nextVaccinationDatetime,
      if (reminderHours != null) 'reminder_hours': reminderHours,
    };
  }

  @override
  List<Object?> get props => [
    weight,
    temperature,
    notes,
    billingPrice,
    billingTaxRate,
    reportData,
    nextVaccinationDatetime,
    reminderHours,
  ];
}

/// Données pour créer une consultation directe.
class ConsultationFormData extends Equatable {
  final String animalId;
  final String? appointmentId;
  final double? weight;
  final int? heartRate;
  final int? respiratoryRate;
  final double? temperature;
  final String? mucousMembranes;
  final String? generalState;
  final String? ownerComplaint;
  final String? symptoms;
  final String? suspicion;
  final String? exams;
  final String? diagnosis;
  final String? evolution;
  final String? notes;

  const ConsultationFormData({
    required this.animalId,
    this.appointmentId,
    this.weight,
    this.heartRate,
    this.respiratoryRate,
    this.temperature,
    this.mucousMembranes,
    this.generalState,
    this.ownerComplaint,
    this.symptoms,
    this.suspicion,
    this.exams,
    this.diagnosis,
    this.evolution,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'animal_id': animalId,
      if (appointmentId != null) 'appointment_id': appointmentId,
      if (weight != null) 'weight': weight,
      if (heartRate != null) 'heart_rate': heartRate,
      if (respiratoryRate != null) 'respiratory_rate': respiratoryRate,
      if (temperature != null) 'temperature': temperature,
      if (mucousMembranes != null) 'mucous_membranes': mucousMembranes,
      if (generalState != null) 'general_state': generalState,
      if (ownerComplaint != null) 'owner_complaint': ownerComplaint,
      if (symptoms != null) 'symptoms': symptoms,
      if (suspicion != null) 'suspicion': suspicion,
      if (exams != null) 'exams': exams,
      if (diagnosis != null) 'diagnosis': diagnosis,
      if (evolution != null) 'evolution': evolution,
      if (notes != null) 'notes': notes,
    };
  }

  @override
  List<Object?> get props => [
    animalId,
    appointmentId,
    weight,
    heartRate,
    respiratoryRate,
    temperature,
    mucousMembranes,
    generalState,
    ownerComplaint,
    symptoms,
    suspicion,
    exams,
    diagnosis,
    evolution,
    notes,
  ];
}

/// Données pour ajouter des traitements.
class TreatmentFormData extends Equatable {
  final String medication;
  final String? dosage;
  final String? duration;
  final String? instructions;
  final String? date;

  const TreatmentFormData({
    required this.medication,
    this.dosage,
    this.duration,
    this.instructions,
    this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'medication': medication,
      if (dosage != null) 'dosage': dosage,
      if (duration != null) 'duration': duration,
      if (instructions != null) 'instructions': instructions,
      if (date != null) 'date': date,
    };
  }

  @override
  List<Object?> get props => [medication, dosage, duration, instructions, date];
}

/// Données pour la délivrance d'une ordonnance.
class DispenseFormData extends Equatable {
  final List<DispenseItemFormData> items;

  const DispenseFormData({required this.items});

  Map<String, dynamic> toJson() {
    return {
      'items': items.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [items];
}

/// Ligne de délivrance.
class DispenseItemFormData extends Equatable {
  final String prescribedMedicationId;
  final double quantityDispensed;
  final String? inventoryItemId;

  const DispenseItemFormData({
    required this.prescribedMedicationId,
    required this.quantityDispensed,
    this.inventoryItemId,
  });

  Map<String, dynamic> toJson() {
    return {
      'prescribed_medication_id': prescribedMedicationId,
      'quantity_dispensed': quantityDispensed,
      if (inventoryItemId != null) 'inventory_item_id': inventoryItemId,
    };
  }

  @override
  List<Object?> get props =>
      [prescribedMedicationId, quantityDispensed, inventoryItemId];
}