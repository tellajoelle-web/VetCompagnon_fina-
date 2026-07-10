import 'user_model.dart';

class AuthResponseModel {
  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final UserModel user;

  AuthResponseModel({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.user,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      accessToken: json['access_token'] as String? ?? json['accessToken'] as String? ?? '',
      refreshToken: json['refresh_token'] as String? ?? json['refreshToken'] as String? ?? '',
      expiresIn: json['expires_in'] as int? ?? json['expiresIn'] as int? ?? 0,
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'expires_in': expiresIn,
      'user': user.toJson(),
    };
  }
}

class RegisterResponseModel {
  final int userId;
  final String role;
  final bool isEmailVerified;
  final bool isSetupCompleted;

  RegisterResponseModel({
    required this.userId,
    required this.role,
    required this.isEmailVerified,
    required this.isSetupCompleted,
  });

  factory RegisterResponseModel.fromJson(Map<String, dynamic> json) {
    return RegisterResponseModel(
      userId: json['user_id'] as int? ?? json['userId'] as int? ?? 0,
      role: json['role'] as String? ?? '',
      isEmailVerified: json['is_email_verified'] as bool? ?? json['isEmailVerified'] as bool? ?? false,
      isSetupCompleted: json['is_setup_completed'] as bool? ?? json['isSetupCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'role': role,
      'is_email_verified': isEmailVerified,
      'is_setup_completed': isSetupCompleted,
    };
  }
}

class VerifyEmailResponse {
  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final UserModel user;
  final String? nextStep;

  VerifyEmailResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.user,
    this.nextStep,
  });

  factory VerifyEmailResponse.fromJson(Map<String, dynamic> json) {
    return VerifyEmailResponse(
      accessToken: json['access_token'] as String? ?? json['accessToken'] as String? ?? '',
      refreshToken: json['refresh_token'] as String? ?? json['refreshToken'] as String? ?? '',
      expiresIn: json['expires_in'] as int? ?? json['expiresIn'] as int? ?? 0,
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      nextStep: json['next_step'] as String? ?? json['nextStep'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'expires_in': expiresIn,
      'user': user.toJson(),
      if (nextStep != null) 'next_step': nextStep,
    };
  }
}

class TokenResponse {
  final String accessToken;
  final int expiresIn;

  TokenResponse({
    required this.accessToken,
    required this.expiresIn,
  });

  factory TokenResponse.fromJson(Map<String, dynamic> json) {
    return TokenResponse(
      accessToken: json['access_token'] as String? ?? json['accessToken'] as String? ?? '',
      expiresIn: json['expires_in'] as int? ?? json['expiresIn'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'expires_in': expiresIn,
    };
  }
}

class PinSessionResponse {
  final String accessToken;
  final int expiresIn;
  final UserModel user;

  PinSessionResponse({
    required this.accessToken,
    required this.expiresIn,
    required this.user,
  });

  factory PinSessionResponse.fromJson(Map<String, dynamic> json) {
    return PinSessionResponse(
      accessToken: json['access_token'] as String? ?? json['accessToken'] as String? ?? '',
      expiresIn: json['expires_in'] as int? ?? json['expiresIn'] as int? ?? 0,
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'expires_in': expiresIn,
      'user': user.toJson(),
    };
  }
}
