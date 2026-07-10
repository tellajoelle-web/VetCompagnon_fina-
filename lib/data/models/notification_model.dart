import 'package:flutter/material.dart';
import 'package:vetcompagnon/core/theme/app_colors.dart';

class AppNotification {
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

  AppNotification({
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

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: (json['id'] ?? '').toString(),
      eventType: json['event_type'] ?? json['type'] ?? '',
      channel: json['channel'] ?? 'in_app',
      titleFr: json['title_fr'] ?? '',
      titleEn: json['title_en'] ?? '',
      bodyFr: json['body_fr'] ?? '',
      bodyEn: json['body_en'] ?? '',
      data: json['data'] as Map<String, dynamic>?,
      isRead: json['is_read'] ?? false,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  String get title => titleFr; // French by default
  String get body => bodyFr;

  String get category {
    switch (eventType) {
      case 'APPOINTMENT_PROPOSAL_SENT':
      case 'SIGNALEMENT_RECEIVED':
        return 'Médical';
      case 'SUBSCRIPTION_NEW':
      case 'SUBSCRIPTION_ENDED':
      case 'LICENSE_RENEWAL_REMINDER_J7':
      case 'LICENSE_RENEWAL_REMINDER_J3':
      case 'LICENSE_RENEWAL_REMINDER_J1':
      case 'LICENSE_RENEWAL_REMINDER_J0':
        return 'Système';
      case 'STOCK_LOW_ALERT':
      case 'STOCK_EXPIRY_ALERT':
        return 'Stock';
      case 'SUPPLIER_ANNOUNCEMENT':
      case 'ORDER_SHIPPED':
        return 'B2B';
      default:
        return 'Autre';
    }
  }

  IconData get icon {
    switch (category) {
      case 'Médical':
        return Icons.medical_services;
      case 'Système':
        return Icons.settings;
      case 'Stock':
        return Icons.inventory_2;
      case 'B2B':
        return Icons.business;
      default:
        return Icons.notifications;
    }
  }

  Color get color {
    switch (category) {
      case 'Médical':
        return AppColors.primary;
      case 'Système':
        return AppColors.secondary;
      case 'Stock':
        return AppColors.warning;
      case 'B2B':
        return AppColors.info;
      default:
        return AppColors.primary;
    }
  }

  AppNotification copyWith({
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
    return AppNotification(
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
}
