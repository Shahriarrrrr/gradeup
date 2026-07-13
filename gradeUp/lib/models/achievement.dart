import 'package:flutter/material.dart';

class Achievement {
  final int? id;
  final String title;
  final String description;
  final String iconPath;
  final DateTime unlockedDate;
  final String category; // 'gpa' | 'study_time' | 'streak' | 'assignment'
  final int points;

  Achievement({
    this.id,
    required this.title,
    this.description = '',
    this.iconPath = '',
    DateTime? unlockedDate,
    this.category = 'gpa',
    this.points = 10,
  }) : unlockedDate = unlockedDate ?? DateTime.now();

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: (json['id'] as num?)?.toInt(),
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      iconPath: json['iconPath'] ?? '',
      unlockedDate: json['unlockedDate'] != null
          ? DateTime.parse(json['unlockedDate']).toLocal()
          : DateTime.now(),
      category: json['category'] ?? 'gpa',
      points: (json['points'] as num?)?.toInt() ?? 10,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'iconPath': iconPath,
        'category': category,
        'points': points,
      };

  /// The backend stores a category, not a Flutter icon; map it here.
  IconData get icon {
    switch (category) {
      case 'gpa':
        return Icons.star;
      case 'streak':
        return Icons.local_fire_department;
      case 'assignment':
        return Icons.event_available;
      case 'study_time':
        return Icons.flash_on;
      default:
        return Icons.emoji_events;
    }
  }

  Color get color {
    switch (category) {
      case 'gpa':
        return const Color(0xFFF59E0B);
      case 'streak':
        return const Color(0xFFEF4444);
      case 'assignment':
        return const Color(0xFF10B981);
      case 'study_time':
        return const Color(0xFF8B5CF6);
      default:
        return const Color(0xFF667EEA);
    }
  }
}
