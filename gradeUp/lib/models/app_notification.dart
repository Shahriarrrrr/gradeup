import 'package:flutter/material.dart';

/// A notification from `GET /api/notifications/`.
///
/// Named `AppNotification` because Flutter already exports a `Notification`
/// class from the widgets library.
class AppNotification {
  final int? id;
  final String title;
  final String body;
  final String category; // 'assignment' | 'grade' | 'system'
  final bool isRead;
  final DateTime createdAt;

  AppNotification({
    this.id,
    required this.title,
    this.body = '',
    this.category = 'system',
    this.isRead = false,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: (json['id'] as num?)?.toInt(),
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      category: json['category'] ?? 'system',
      isRead: json['isRead'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt']).toLocal()
          : DateTime.now(),
    );
  }

  IconData get icon {
    switch (category) {
      case 'assignment':
        return Icons.assignment_outlined;
      case 'grade':
        return Icons.grade_outlined;
      default:
        return Icons.info_outline;
    }
  }

  Color get color {
    switch (category) {
      case 'assignment':
        return const Color(0xFFF59E0B);
      case 'grade':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFF667EEA);
    }
  }
}
