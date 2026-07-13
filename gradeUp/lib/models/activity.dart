/// An entry in the "Recent Activity" feed (`GET /api/activities/`).
class Activity {
  final int? id;
  final String action;
  final String course;
  final DateTime timestamp;

  Activity({
    this.id,
    required this.action,
    this.course = '',
    required this.timestamp,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: (json['id'] as num?)?.toInt(),
      action: json['action'] ?? '',
      course: json['course'] ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp']).toLocal()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'action': action,
        'course': course,
        'timestamp': timestamp.toUtc().toIso8601String(),
      };
}
