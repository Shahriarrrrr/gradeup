/// Models for the teacher's side of the app.

/// A course the logged-in teacher teaches.
class TeacherCourse {
  final int id;
  final String code;
  final String name;
  final int credits;
  final String department;
  final String teacher;
  final int studentCount;

  const TeacherCourse({
    required this.id,
    required this.code,
    required this.name,
    this.credits = 3,
    this.department = '',
    this.teacher = '',
    this.studentCount = 0,
  });

  factory TeacherCourse.fromJson(Map<String, dynamic> json) {
    return TeacherCourse(
      id: (json['id'] as num?)?.toInt() ?? 0,
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      credits: (json['credits'] as num?)?.toInt() ?? 3,
      department: json['department'] ?? '',
      teacher: json['teacher'] ?? '',
      studentCount: (json['studentCount'] as num?)?.toInt() ?? 0,
    );
  }
}

/// One row of a teacher's gradebook: a student enrolled in one of their courses.
class RosterEntry {
  final int id; // enrollment id — what you PATCH to post a grade
  final String studentName;
  final String studentId;
  final String department;
  final String grade;
  final String trimester;

  const RosterEntry({
    required this.id,
    required this.studentName,
    required this.studentId,
    this.department = '',
    this.grade = '',
    this.trimester = '',
  });

  bool get isGraded => grade.isNotEmpty;

  factory RosterEntry.fromJson(Map<String, dynamic> json) {
    return RosterEntry(
      id: (json['id'] as num?)?.toInt() ?? 0,
      studentName: json['studentName'] ?? '',
      studentId: json['studentId'] ?? '',
      department: json['department'] ?? '',
      grade: json['grade'] ?? '',
      trimester: json['trimester'] ?? '',
    );
  }
}

/// A catalogue course, used by the student's "add course" picker.
class CatalogCourse {
  final int id;
  final String code;
  final String name;
  final int credits;
  final String department;
  final String teacher;

  const CatalogCourse({
    required this.id,
    required this.code,
    required this.name,
    this.credits = 3,
    this.department = '',
    this.teacher = '',
  });

  String get label => '$code — $name';

  factory CatalogCourse.fromJson(Map<String, dynamic> json) {
    return CatalogCourse(
      id: (json['id'] as num?)?.toInt() ?? 0,
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      credits: (json['credits'] as num?)?.toInt() ?? 3,
      department: json['department'] ?? '',
      teacher: json['teacher'] ?? '',
    );
  }
}

/// The grades a teacher is allowed to post (mirrors Enrollment.GRADE_POINTS).
const kGradeOptions = [
  'A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'C-', 'D+', 'D', 'F',
];
