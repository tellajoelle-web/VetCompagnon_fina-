/// Modèle d'enregistrement de pesée.
library;

import 'package:equatable/equatable.dart';

//import 'user_model.dart';
import 'summary_models.dart';


/// Modèle d'enregistrement de pesée.
class WeightRecordModel extends Equatable {
  final String id;
  final double weight;
  final String date;
  final UserSummaryModel? recordedBy;
  final double? currentWeight;

  const WeightRecordModel({
    required this.id,
    required this.weight,
    required this.date,
    this.recordedBy,
    this.currentWeight,
  });

  factory WeightRecordModel.fromJson(Map<String, dynamic> json) {
    return WeightRecordModel(
      id: json['id'] as String,
      weight: (json['weight'] as num).toDouble(),
      date: json['date'] as String,
      recordedBy: json['recorded_by'] != null
          ? UserSummaryModel.fromJson(
        json['recorded_by'] as Map<String, dynamic>,
      )
          : null,
      currentWeight: (json['current_weight'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'weight': weight,
      'date': date,
      if (recordedBy != null) 'recorded_by': recordedBy!.toJson(),
      if (currentWeight != null) 'current_weight': currentWeight,
    };
  }

  /// Date sous forme de DateTime.
  DateTime? get dateTime => DateTime.tryParse(date);

  @override
  List<Object?> get props => [id, weight, date, recordedBy, currentWeight];
}

/// Données pour enregistrer une pesée.
class WeightRecordData extends Equatable {
  final double weight;
  final String date;

  const WeightRecordData({
    required this.weight,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'weight': weight,
      'date': date,
    };
  }

  @override
  List<Object?> get props => [weight, date];
}

/// Historique de poids d'un animal.
class WeightHistoryModel extends Equatable {
  final String animalId;
  final String animalName;
  final double currentWeight;
  final List<WeightRecordModel> records;

  const WeightHistoryModel({
    required this.animalId,
    required this.animalName,
    required this.currentWeight,
    required this.records,
  });

  factory WeightHistoryModel.fromJson(Map<String, dynamic> json) {
    return WeightHistoryModel(
      animalId: json['animal_id'] as String,
      animalName: json['animal_name'] as String,
      currentWeight: (json['current_weight'] as num).toDouble(),
      records: (json['records'] as List<dynamic>)
          .map((e) => WeightRecordModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'animal_id': animalId,
      'animal_name': animalName,
      'current_weight': currentWeight,
      'records': records.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [animalId, animalName, currentWeight, records];
}