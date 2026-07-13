/// A course as the student sees it — really their *enrolment*: the catalogue
/// course plus their own grade. [id] is the enrolment id, which is what you
/// PATCH or DELETE.
class Course {
  final int? id;
  final String name;
  final String code;
  final String grade;
  final int credits;
  final String semester; // the trimester it was taken in, e.g. "Summer 2026"
  final String teacher;

  Course({
    this.id,
    required this.name,
    required this.code,
    required this.grade,
    required this.credits,
    required this.semester,
    this.teacher = '',
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      grade: json['grade'] ?? '',
      credits: (json['credits'] as num?)?.toInt() ?? 0,
      semester: json['semester'] ?? '',
      teacher: json['teacher'] ?? '',
    );
  }

  /// Body for a create/update request. `name` and `credits` come from the
  /// catalogue entry the `code` points at, so the server ignores them.
  Map<String, dynamic> toJson() => {
        'code': code,
        'grade': grade,
        'semester': semester,
      };

  Course copyWith({
    int? id,
    String? name,
    String? code,
    String? grade,
    int? credits,
    String? semester,
    String? teacher,
  }) {
    return Course(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      grade: grade ?? this.grade,
      credits: credits ?? this.credits,
      semester: semester ?? this.semester,
      teacher: teacher ?? this.teacher,
    );
  }

  /// Grade points on a 4.0 scale, used for GPA and performance breakdowns.
  double get gradePoints {
    switch (grade) {
      case 'A+':
      case 'A':
        return 4.0;
      case 'A-':
        return 3.7;
      case 'B+':
        return 3.3;
      case 'B':
        return 3.0;
      case 'B-':
        return 2.7;
      case 'C+':
        return 2.3;
      case 'C':
        return 2.0;
      case 'D':
        return 1.0;
      default:
        return 0.0;
    }
  }
}
