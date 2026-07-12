/// Modèle de réponse d'authentification.
library;

import 'package:equatable/equatable.dart';

import 'user_model.dart';

/// Modèle de réponse d'authentification.
class AuthResponse extends Equatable {
  final String? accessToken;
  final String? refreshToken;
  final int? expiresIn;
  final UserModel? user;
  final String? message;
  final String? missing;
  final String? nextStep;
  final Map<String, dynamic>? data; // ✅ AJOUTÉ — données supplémentaires (user_id, etc.)

  const AuthResponse({
    this.accessToken,
    this.refreshToken,
    this.expiresIn,
    this.user,
    this.message,
    this.missing,
    this.nextStep,
    this.data,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final rootData = json['data'] as Map<String, dynamic>?;

    final userJson = json['user'] as Map<String, dynamic>? ??
        rootData?['user'] as Map<String, dynamic>?;

    return AuthResponse(
      accessToken: json['access_token'] as String? ??
          rootData?['access_token'] as String?,
      refreshToken: json['refresh_token'] as String? ??
          rootData?['refresh_token'] as String?,
      expiresIn: json['expires_in'] as int? ??
          rootData?['expires_in'] as int?,
      user: userJson != null ? UserModel.fromJson(userJson) : null,
      message: json['message'] as String?,
      missing: json['missing'] as String?,
      nextStep: json['next_step'] as String? ??
          rootData?['next_step'] as String?,
      data: rootData, // ✅ AJOUTÉ
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (accessToken != null) 'access_token': accessToken,
      if (refreshToken != null) 'refresh_token': refreshToken,
      if (expiresIn != null) 'expires_in': expiresIn,
      if (user != null) 'user': user!.toJson(),
      if (message != null) 'message': message,
      if (missing != null) 'missing': missing,
      if (nextStep != null) 'next_step': nextStep,
      if (data != null) 'data': data,
    };
  }

  @override
  List<Object?> get props => [
    accessToken,
    refreshToken,
    expiresIn,
    user,
    message,
    missing,
    nextStep,
    data,
  ];
}