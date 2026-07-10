import 'package:flutter/material.dart';

import 'package:vetcompagnon/config/app_config.dart';
import 'package:vetcompagnon/core/theme/app_colors.dart';

class HospitalizationModel {
  final String id;
  final String? appointmentId;
  final String? animalId;
  final String? clinicId;
  final String? admissionDate;
  final String? dischargeDate;
  final String? admissionReason;
  final String? cageNumber;
  final String? responsibleVetId;
  final String status; // ADMITTED, DISCHARGED
  final bool isBilled;
  final HospAnimal? animal;
  final HospVet? responsibleVet;
  final String? dischargeSummary;
  final String? dischargeInstructions;
  final List<HospitalizationLog> logs;

  const HospitalizationModel({
    required this.id,
    this.appointmentId,
    this.animalId,
    this.clinicId,
    this.admissionDate,
    this.dischargeDate,
    this.admissionReason,
    this.cageNumber,
    this.responsibleVetId,
    required this.status,
    this.isBilled = false,
    this.animal,
    this.responsibleVet,
    this.dischargeSummary,
    this.dischargeInstructions,
    this.logs = const [],
  });

  factory HospitalizationModel.fromJson(Map<String, dynamic> json) {
    return HospitalizationModel(
      id: json['id'] ?? '',
      appointmentId: json['appointment_id'],
      animalId: json['animal_id'],
      clinicId: json['clinic_id'],
      admissionDate: json['admission_date'],
      dischargeDate: json['discharge_date'],
      admissionReason: json['admission_reason'],
      cageNumber: json['cage_number'],
      responsibleVetId: json['responsible_vet_id'],
      status: json['status'] ?? 'ADMITTED',
      isBilled: json['is_billed'] ?? false,
      animal: json['animal'] != null ? HospAnimal.fromJson(json['animal']) : null,
      responsibleVet: json['responsible_vet'] != null ? HospVet.fromJson(json['responsible_vet']) : null,
      dischargeSummary: json['discharge_summary'],
      dischargeInstructions: json['discharge_instructions'],
      logs: (json['logs'] as List? ?? []).map((l) => HospitalizationLog.fromJson(l)).toList(),
    );
  }

  String get statusLabel => status == 'ADMITTED' ? 'Hospitalisé' : 'Sorti';
  Color get statusColor => status == 'ADMITTED' ? AppColors.statusActive : AppColors.statusCompleted;
}

class HospAnimal {
  final String id;
  final String name;
  final String? speciesId;
  final String? speciesName;

  const HospAnimal({required this.id, required this.name, this.speciesId, this.speciesName});

  factory HospAnimal.fromJson(Map<String, dynamic> json) {
    return HospAnimal(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      speciesId: json['species_id'],
      speciesName: json['species'] is Map ? json['species']['name'] : json['species'],
    );
  }
}

class HospVet {
  final String id;
  final String firstName;
  final String lastName;

  const HospVet({required this.id, required this.firstName, required this.lastName});

  factory HospVet.fromJson(Map<String, dynamic> json) {
    return HospVet(
      id: json['id'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
    );
  }

  String get fullName => '$firstName $lastName'.trim();
}

class HospitalizationLog {
  final String id;
  final String? logDatetime;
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
  final HospVet? performedBy;

  const HospitalizationLog({
    required this.id,
    this.logDatetime,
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
    this.performedBy,
  });

  factory HospitalizationLog.fromJson(Map<String, dynamic> json) {
    return HospitalizationLog(
      id: json['id'] ?? '',
      logDatetime: json['log_datetime'],
      weight: (json['weight'] as num?)?.toDouble(),
      temperature: (json['temperature'] as num?)?.toDouble(),
      heartRate: json['heart_rate'] as int?,
      respiratoryRate: json['respiratory_rate'] as int?,
      appetite: json['appetite'],
      behavior: json['behavior'],
      urination: json['urination'],
      defecation: json['defecation'],
      treatmentsGiven: json['treatments_given'],
      observations: json['observations'],
      performedBy: json['performed_by'] != null ? HospVet.fromJson(json['performed_by']) : null,
    );
  }
}
