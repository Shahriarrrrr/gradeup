/// A completed semester (`GET /api/semesters/`). Drives the GPA trend chart and
/// the semester-wise breakdown on the performance screen.
class SemesterRecord {
  final int? id;
  final String name; // "Fall 2024"
  final double gpa;
  final int credits;
  final int coursesCount;
  final int order; // chronological, oldest first

  SemesterRecord({
    this.id,
    required this.name,
    required this.gpa,
    this.credits = 0,
    this.coursesCount = 0,
    this.order = 0,
  });

  /// "Fall 2024" -> "Fall 24", for cramped chart axis labels.
  String get shortName {
    final parts = name.split(' ');
    if (parts.length != 2 || parts[1].length != 4) return name;
    return '${parts[0]} ${parts[1].substring(2)}';
  }

  factory SemesterRecord.fromJson(Map<String, dynamic> json) {
    return SemesterRecord(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] ?? '',
      gpa: (json['gpa'] as num?)?.toDouble() ?? 0.0,
      credits: (json['credits'] as num?)?.toInt() ?? 0,
      coursesCount: (json['coursesCount'] as num?)?.toInt() ?? 0,
      order: (json['order'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'gpa': gpa,
        'credits': credits,
        'coursesCount': coursesCount,
        'order': order,
      };
}
