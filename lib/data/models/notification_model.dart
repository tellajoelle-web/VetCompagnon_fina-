/// Modèle de notification.
library;

import 'package:equatable/equatable.dart';

/// Modèle de notification in-app.
class NotificationModel extends Equatable {
  final String id;
  final String eventType;
  final String channel;
  final String titleFr;
  final String titleEn;
  final String bodyFr;
  final String bodyEn;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.eventType,
    required this.channel,
    required this.titleFr,
    required this.titleEn,
    required this.bodyFr,
    required this.bodyEn,
    this.data,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      eventType: json['event_type'] as String,
      channel: json['channel'] as String,
      titleFr: json['title_fr'] as String,
      titleEn: json['title_en'] as String,
      bodyFr: json['body_fr'] as String,
      bodyEn: json['body_en'] as String,
      data: json['data'] as Map<String, dynamic>?,
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'event_type': eventType,
      'channel': channel,
      'title_fr': titleFr,
      'title_en': titleEn,
      'body_fr': bodyFr,
      'body_en': bodyEn,
      if (data != null) 'data': data,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
    };
  }

  NotificationModel copyWith({
    String? id,
    String? eventType,
    String? channel,
    String? titleFr,
    String? titleEn,
    String? bodyFr,
    String? bodyEn,
    Map<String, dynamic>? data,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      eventType: eventType ?? this.eventType,
      channel: channel ?? this.channel,
      titleFr: titleFr ?? this.titleFr,
      titleEn: titleEn ?? this.titleEn,
      bodyFr: bodyFr ?? this.bodyFr,
      bodyEn: bodyEn ?? this.bodyEn,
      data: data ?? this.data,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Titre en français (par défaut).
  String get title => titleFr;

  /// Corps en français (par défaut).
  String get body => bodyFr;

  @override
  List<Object?> get props =>
      [id, eventType, channel, titleFr, titleEn, bodyFr, bodyEn, data, isRead, createdAt];
}

/// Réponse de la liste des notifications.
class NotificationsListModel extends Equatable {
  final int unreadCount;
  final List<NotificationModel> notifications;

  const NotificationsListModel({
    required this.unreadCount,
    required this.notifications,
  });

  factory NotificationsListModel.fromJson(Map<String, dynamic> json) {
    return NotificationsListModel(
      unreadCount: json['unread_count'] as int? ?? 0,
      notifications: (json['notifications'] as List<dynamic>)
          .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [unreadCount, notifications];
}

/// Modèle de campagne de notification.
class CampaignModel extends Equatable {
  final String id;
  final String scope;
  final String title;
  final String description;
  final String? imageUrl;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final int recipientsCount;
  final DateTime createdAt;

  const CampaignModel({
    required this.id,
    required this.scope,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.recipientsCount,
    required this.createdAt,
  });

  factory CampaignModel.fromJson(Map<String, dynamic> json) {
    return CampaignModel(
      id: json['id'] as String,
      scope: json['scope'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      imageUrl: json['image_url'] as String?,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      status: json['status'] as String,
      recipientsCount: json['recipients_count'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'scope': scope,
      'title': title,
      'description': description,
      if (imageUrl != null) 'image_url': imageUrl,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'status': status,
      'recipients_count': recipientsCount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Vérifie si la campagne est active.
  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }

  @override
  List<Object?> get props => [
    id,
    scope,
    title,
    description,
    imageUrl,
    startDate,
    endDate,
    status,
    recipientsCount,
    createdAt,
  ];
}

/// Données pour créer une campagne.
class CampaignFormData extends Equatable {
  final String scope;
  final String title;
  final String description;
  final String? imageUrl;
  final String? startDate;
  final String? endDate;
  final String? clinicId;
  final String? targetUserId;
  final List<String>? targetUserIds;

  const CampaignFormData({
    required this.scope,
    required this.title,
    required this.description,
    this.imageUrl,
    this.startDate,
    this.endDate,
    this.clinicId,
    this.targetUserId,
    this.targetUserIds,
  });

  Map<String, dynamic> toJson() {
    return {
      'scope': scope,
      'title': title,
      'description': description,
      if (imageUrl != null) 'image_url': imageUrl,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (clinicId != null) 'clinic_id': clinicId,
      if (targetUserId != null) 'target_user_id': targetUserId,
      if (targetUserIds != null) 'target_user_ids': targetUserIds,
    };
  }

  @override
  List<Object?> get props => [
    scope,
    title,
    description,
    imageUrl,
    startDate,
    endDate,
    clinicId,
    targetUserId,
    targetUserIds,
  ];
}