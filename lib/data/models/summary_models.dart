/// Modèles de résumé (summary) utilisés par plusieurs modèles.
///
/// Ce fichier évite les imports circulaires entre les modèles principaux.
library;

import 'package:equatable/equatable.dart';

/// Modèle résumé d'animal.
class AnimalSummaryModel extends Equatable {
  final String id;
  final String name;
  final String? species;
  final String? breed;
  final String? photoUrl;

  const AnimalSummaryModel({
    required this.id,
    required this.name,
    this.species,
    this.breed,
    this.photoUrl,
  });

  factory AnimalSummaryModel.fromJson(Map<String, dynamic> json) {
    return AnimalSummaryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      species: json['species'] as String?,
      breed: json['breed'] as String?,
      photoUrl: json['photo_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (species != null) 'species': species,
      if (breed != null) 'breed': breed,
      if (photoUrl != null) 'photo_url': photoUrl,
    };
  }

  @override
  List<Object?> get props => [id, name, species, breed, photoUrl];
}

/// Modèle résumé de rendez-vous.
class AppointmentSummaryModel extends Equatable {
  final String id;
  final String? description;

  const AppointmentSummaryModel({
    required this.id,
    this.description,
  });

  factory AppointmentSummaryModel.fromJson(Map<String, dynamic> json) {
    return AppointmentSummaryModel(
      id: json['id'] as String,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (description != null) 'description': description,
    };
  }

  @override
  List<Object?> get props => [id, description];
}

/// Modèle résumé de signalement.
class SignalementSummaryModel extends Equatable {
  final String id;
  final String? description;

  const SignalementSummaryModel({
    required this.id,
    this.description,
  });

  factory SignalementSummaryModel.fromJson(Map<String, dynamic> json) {
    return SignalementSummaryModel(
      id: json['id'] as String,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (description != null) 'description': description,
    };
  }

  @override
  List<Object?> get props => [id, description];
}

/// Modèle résumé de clinique.
class ClinicSummaryModel extends Equatable {
  final String id;
  final String name;

  const ClinicSummaryModel({
    required this.id,
    required this.name,
  });

  factory ClinicSummaryModel.fromJson(Map<String, dynamic> json) {
    return ClinicSummaryModel(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  @override
  List<Object?> get props => [id, name];
}

/// Modèle résumé d'utilisateur.
class UserSummaryModel extends Equatable {
  final String id;
  final String? firstName;
  final String? lastName;
  final String? fullName;
  final String? phone;
  final String? photoUrl;

  const UserSummaryModel({
    required this.id,
    this.firstName,
    this.lastName,
    this.fullName,
    this.phone,
    this.photoUrl,
  });

  factory UserSummaryModel.fromJson(Map<String, dynamic> json) {
    return UserSummaryModel(
      id: json['id'] as String,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      fullName: json['full_name'] as String?,
      phone: json['phone'] as String?,
      photoUrl: json['photo_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (photoUrl != null) 'photo_url': photoUrl,
    };
  }

  /// Nom complet de l'utilisateur.
  String get displayName => fullName ?? [firstName, lastName]
      .where((s) => s != null && s.isNotEmpty)
      .join(' ');

  @override
  List<Object?> get props => [id, firstName, lastName, fullName, phone, photoUrl];
}