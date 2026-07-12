/// Modèle d'animal.
library;

import 'package:equatable/equatable.dart';

//import 'user_model.dart';
import 'summary_models.dart';


/// Sexe de l'animal.
enum AnimalSex {
  male('MALE'),
  female('FEMALE'),
  unknown('UNKNOWN');

  final String value;
  const AnimalSex(this.value);

  static AnimalSex fromString(String? value) {
    return AnimalSex.values.firstWhere(
          (sex) => sex.value == value?.toUpperCase(),
      orElse: () => AnimalSex.unknown,
    );
  }
}

/// Statut de l'animal.
enum AnimalStatus {
  active('ACTIVE'),
  archived('ARCHIVED'),
  deceased('DECEASED');

  final String value;
  const AnimalStatus(this.value);

  static AnimalStatus fromString(String? value) {
    return AnimalStatus.values.firstWhere(
          (status) => status.value == value?.toUpperCase(),
      orElse: () => AnimalStatus.active,
    );
  }
}

/// Modèle d'espèce.
class SpeciesModel extends Equatable {
  final String id;
  final String name;
  final String? icon;

  const SpeciesModel({
    required this.id,
    required this.name,
    this.icon,
  });

  factory SpeciesModel.fromJson(Map<String, dynamic> json) {
    return SpeciesModel(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (icon != null) 'icon': icon,
    };
  }

  @override
  List<Object?> get props => [id, name, icon];
}

/// Modèle de race.
class BreedModel extends Equatable {
  final String id;
  final String name;

  const BreedModel({
    required this.id,
    required this.name,
  });

  factory BreedModel.fromJson(Map<String, dynamic> json) {
    return BreedModel(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  @override
  List<Object?> get props => [id, name];
}

/// Modèle d'animal complet.
class AnimalModel extends Equatable {
  final String id;
  final String name;
  final SpeciesModel? species;
  final BreedModel? breed;
  final String? birthDate;
  final String? age;
  final String sex;
  final String? photoUrl;
  final String? colorSigns;
  final String? microchip;
  final String? allergies;
  final String? chronicDiseases;
  final String? medicalNotes;
  final double? currentWeight;
  final String status;
  final String? customSpecies;
  final String? customBreed;
  final UserSummaryModel? owner;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AnimalModel({
    required this.id,
    required this.name,
    this.species,
    this.breed,
    this.birthDate,
    this.age,
    required this.sex,
    this.photoUrl,
    this.colorSigns,
    this.microchip,
    this.allergies,
    this.chronicDiseases,
    this.medicalNotes,
    this.currentWeight,
    required this.status,
    this.customSpecies,
    this.customBreed,
    this.owner,
    this.createdAt,
    this.updatedAt,
  });

  factory AnimalModel.fromJson(Map<String, dynamic> json) {
    return AnimalModel(
      id: json['id'] as String,
      name: json['name'] as String,
      species: json['species'] != null
          ? SpeciesModel.fromJson(json['species'] as Map<String, dynamic>)
          : null,
      breed: json['breed'] != null
          ? BreedModel.fromJson(json['breed'] as Map<String, dynamic>)
          : null,
      birthDate: json['birth_date'] as String?,
      age: json['age'] as String?,
      sex: json['sex'] as String,
      photoUrl: json['photo_url'] as String?,
      colorSigns: json['color_signs'] as String?,
      microchip: json['microchip'] as String?,
      allergies: json['allergies'] as String?,
      chronicDiseases: json['chronic_diseases'] as String?,
      medicalNotes: json['medical_notes'] as String?,
      currentWeight: (json['current_weight'] as num?)?.toDouble(),
      status: json['status'] as String? ?? 'ACTIVE',
      customSpecies: json['custom_species'] as String?,
      customBreed: json['custom_breed'] as String?,
      owner: json['owner'] != null
          ? UserSummaryModel.fromJson(json['owner'] as Map<String, dynamic>)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (species != null) 'species': species!.toJson(),
      if (breed != null) 'breed': breed!.toJson(),
      if (birthDate != null) 'birth_date': birthDate,
      if (age != null) 'age': age,
      'sex': sex,
      if (photoUrl != null) 'photo_url': photoUrl,
      if (colorSigns != null) 'color_signs': colorSigns,
      if (microchip != null) 'microchip': microchip,
      if (allergies != null) 'allergies': allergies,
      if (chronicDiseases != null) 'chronic_diseases': chronicDiseases,
      if (medicalNotes != null) 'medical_notes': medicalNotes,
      if (currentWeight != null) 'current_weight': currentWeight,
      'status': status,
      if (customSpecies != null) 'custom_species': customSpecies,
      if (customBreed != null) 'custom_breed': customBreed,
      if (owner != null) 'owner': owner!.toJson(),
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  AnimalModel copyWith({
    String? id,
    String? name,
    SpeciesModel? species,
    BreedModel? breed,
    String? birthDate,
    String? age,
    String? sex,
    String? photoUrl,
    String? colorSigns,
    String? microchip,
    String? allergies,
    String? chronicDiseases,
    String? medicalNotes,
    double? currentWeight,
    String? status,
    String? customSpecies,
    String? customBreed,
    UserSummaryModel? owner,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AnimalModel(
      id: id ?? this.id,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      birthDate: birthDate ?? this.birthDate,
      age: age ?? this.age,
      sex: sex ?? this.sex,
      photoUrl: photoUrl ?? this.photoUrl,
      colorSigns: colorSigns ?? this.colorSigns,
      microchip: microchip ?? this.microchip,
      allergies: allergies ?? this.allergies,
      chronicDiseases: chronicDiseases ?? this.chronicDiseases,
      medicalNotes: medicalNotes ?? this.medicalNotes,
      currentWeight: currentWeight ?? this.currentWeight,
      status: status ?? this.status,
      customSpecies: customSpecies ?? this.customSpecies,
      customBreed: customBreed ?? this.customBreed,
      owner: owner ?? this.owner,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Sexe sous forme d'enum.
  AnimalSex get animalSex => AnimalSex.fromString(sex);

  /// Statut sous forme d'enum.
  AnimalStatus get animalStatus => AnimalStatus.fromString(status);

  /// Vérifie si l'animal est actif.
  bool get isActive => status == 'ACTIVE';

  @override
  List<Object?> get props => [
    id,
    name,
    species,
    breed,
    birthDate,
    age,
    sex,
    photoUrl,
    colorSigns,
    microchip,
    allergies,
    chronicDiseases,
    medicalNotes,
    currentWeight,
    status,
    customSpecies,
    customBreed,
    owner,
    createdAt,
    updatedAt,
  ];
}

/// Données pour créer/mettre à jour un animal.
class AnimalFormData extends Equatable {
  final String name;
  final String speciesId;
  final String? breedId;
  final String? birthDate;
  final String sex;
  final String? colorSigns;
  final String? microchip;
  final String? allergies;
  final String? chronicDiseases;
  final String? medicalNotes;
  final String? ownerId;
  final String? customSpecies;
  final String? customBreed;

  const AnimalFormData({
    required this.name,
    required this.speciesId,
    this.breedId,
    this.birthDate,
    required this.sex,
    this.colorSigns,
    this.microchip,
    this.allergies,
    this.chronicDiseases,
    this.medicalNotes,
    this.ownerId,
    this.customSpecies,
    this.customBreed,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'species_id': speciesId,
      if (breedId != null) 'breed_id': breedId,
      if (birthDate != null) 'birth_date': birthDate,
      'sex': sex,
      if (colorSigns != null) 'color_signs': colorSigns,
      if (microchip != null) 'microchip': microchip,
      if (allergies != null) 'allergies': allergies,
      if (chronicDiseases != null) 'chronic_diseases': chronicDiseases,
      if (medicalNotes != null) 'medical_notes': medicalNotes,
      if (ownerId != null) 'owner_id': ownerId,
      if (customSpecies != null) 'custom_species': customSpecies,
      if (customBreed != null) 'custom_breed': customBreed,
    };
  }

  @override
  List<Object?> get props => [
    name,
    speciesId,
    breedId,
    birthDate,
    sex,
    colorSigns,
    microchip,
    allergies,
    chronicDiseases,
    medicalNotes,
    ownerId,
    customSpecies,
    customBreed,
  ];
}