class Assignment {
  final int? id;
  final String title;
  final String course;
  final DateTime dueDate;
  final String status;
  final String description;
  final String priority; // 'high' | 'medium' | 'low'

  Assignment({
    this.id,
    required this.title,
    required this.course,
    required this.dueDate,
    required this.status,
    this.description = '',
    this.priority = 'medium',
  });

  static const List<String> statuses = ['Not Started', 'In Progress', 'Completed'];

  bool get isCompleted => status == 'Completed';

  int get daysLeft => dueDate.difference(DateTime.now()).inDays;

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: (json['id'] as num?)?.toInt(),
      title: json['title'] ?? '',
      course: json['course'] ?? '',
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate']).toLocal()
          : DateTime.now(),
      status: json['status'] ?? 'Not Started',
      description: json['description'] ?? '',
      priority: json['priority'] ?? 'medium',
    );
  }

  /// Body for a create/update request. The server assigns [id], so it is omitted.
  Map<String, dynamic> toJson() => {
        'title': title,
        'course': course,
        'dueDate': dueDate.toUtc().toIso8601String(),
        'status': status,
        'description': description,
        'priority': priority,
      };

  Assignment copyWith({
    int? id,
    String? title,
    String? course,
    DateTime? dueDate,
    String? status,
    String? description,
    String? priority,
  }) {
    return Assignment(
      id: id ?? this.id,
      title: title ?? this.title,
      course: course ?? this.course,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      description: description ?? this.description,
      priority: priority ?? this.priority,
    );
  }
}
