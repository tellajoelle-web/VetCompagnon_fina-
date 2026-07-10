import 'package:vetcompagnon/config/app_config.dart';

class Species {
  final String id;
  final String name;
  final String? icon;

  const Species({required this.id, required this.name, this.icon});

  factory Species.fromJson(Map<String, dynamic> json) {
    return Species(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      icon: json['icon']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (icon != null) 'icon': icon,
      };

  Species copyWith({String? id, String? name, String? icon}) => Species(
        id: id ?? this.id,
        name: name ?? this.name,
        icon: icon ?? this.icon,
      );
}

class Breed {
  final String id;
  final String name;

  const Breed({required this.id, required this.name});

  factory Breed.fromJson(Map<String, dynamic> json) {
    return Breed(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
      };

  Breed copyWith({String? id, String? name}) => Breed(
        id: id ?? this.id,
        name: name ?? this.name,
      );
}

class AnimalOwner {
  final String id;
  final String firstName;
  final String lastName;
  final String? phone;
  final String? photoUrl;

  const AnimalOwner({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.phone,
    this.photoUrl,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory AnimalOwner.fromJson(Map<String, dynamic> json) {
    return AnimalOwner(
      id: json['id']?.toString() ?? '',
      firstName: json['first_name']?.toString() ??
          json['firstName']?.toString() ??
          '',
      lastName: json['last_name']?.toString() ??
          json['lastName']?.toString() ??
          '',
      phone: json['phone']?.toString(),
      photoUrl:
          json['photo_url']?.toString() ?? json['photoUrl']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'first_name': firstName,
        'last_name': lastName,
        if (phone != null) 'phone': phone,
        if (photoUrl != null) 'photo_url': photoUrl,
      };

  AnimalOwner copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? phone,
    String? photoUrl,
  }) =>
      AnimalOwner(
        id: id ?? this.id,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        phone: phone ?? this.phone,
        photoUrl: photoUrl ?? this.photoUrl,
      );
}

class AnimalModel {
  final String id;
  final String name;
  final Species? species;
  final Breed? breed;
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
  final AnimalOwner? owner;
  final String? createdAt;
  final String? updatedAt;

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

  String get sexLabel {
    switch (sex.toUpperCase()) {
      case 'MALE':
        return 'Mâle';
      case 'FEMALE':
        return 'Femelle';
      default:
        return 'Inconnu';
    }
  }

  String get statusLabel {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return 'Actif';
      case 'ARCHIVED':
        return 'Archivé';
      case 'DECEASED':
        return 'Décédé';
      default:
        return status;
    }
  }

  String? get displayPhotoUrl {
    final url = photoUrl;
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    return '${AppConfig.r2BaseUrl}$url';
  }

  factory AnimalModel.fromJson(Map<String, dynamic> json) {
    return AnimalModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      species: json['species'] is Map<String, dynamic>
          ? Species.fromJson(json['species'] as Map<String, dynamic>)
          : null,
      breed: json['breed'] is Map<String, dynamic>
          ? Breed.fromJson(json['breed'] as Map<String, dynamic>)
          : null,
      birthDate: json['birth_date']?.toString() ??
          json['birthDate']?.toString(),
      age: json['age']?.toString(),
      sex: json['sex']?.toString() ?? 'UNKNOWN',
      photoUrl:
          json['photo_url']?.toString() ?? json['photoUrl']?.toString(),
      colorSigns: json['color_signs']?.toString() ??
          json['colorSigns']?.toString(),
      microchip: json['microchip']?.toString(),
      allergies: json['allergies']?.toString(),
      chronicDiseases: json['chronic_diseases']?.toString() ??
          json['chronicDiseases']?.toString(),
      medicalNotes: json['medical_notes']?.toString() ??
          json['medicalNotes']?.toString(),
      currentWeight: _parseDouble(json['current_weight'] ?? json['currentWeight']),
      status: json['status']?.toString() ?? 'ACTIVE',
      customSpecies: json['custom_species']?.toString() ??
          json['customSpecies']?.toString(),
      customBreed:
          json['custom_breed']?.toString() ?? json['customBreed']?.toString(),
      owner: json['owner'] is Map<String, dynamic>
          ? AnimalOwner.fromJson(json['owner'] as Map<String, dynamic>)
          : null,
      createdAt:
          json['created_at']?.toString() ?? json['createdAt']?.toString(),
      updatedAt:
          json['updated_at']?.toString() ?? json['updatedAt']?.toString(),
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
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    };
  }

  AnimalModel copyWith({
    String? id,
    String? name,
    Species? species,
    Breed? breed,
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
    AnimalOwner? owner,
    String? createdAt,
    String? updatedAt,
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

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
