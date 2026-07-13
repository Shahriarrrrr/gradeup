/// The signed-in student, as returned by `GET /api/profile/`.
class StudentProfile {
  final int? id;
  final String name;
  final String email;
  final String studentId;
  final String university;
  final String department; // full name, e.g. "Computer Science & Engineering"
  final String departmentShort; // "CSE"
  final String departmentCode; // "011"
  final String intake; // "Fall 2021", decoded from the student ID
  final int semester;
  final String profileImage;
  final DateTime joinDate;

  final double currentGPA;
  final double targetGPA;
  final int completedCredits;
  final int totalCredits;
  final int totalStudyHours;
  final int studyStreak;
  final int longestStreak;
  final int classRank;
  final int classSize;

  final bool pushNotifications;
  final bool emailNotifications;
  final bool gradeUpdates;
  final String language;

  StudentProfile({
    this.id,
    this.name = '',
    this.email = '',
    this.studentId = '',
    this.university = '',
    this.department = '',
    this.departmentShort = '',
    this.departmentCode = '',
    this.intake = '',
    this.semester = 1,
    this.profileImage = '',
    DateTime? joinDate,
    this.currentGPA = 0.0,
    this.targetGPA = 4.0,
    this.completedCredits = 0,
    this.totalCredits = 120,
    this.totalStudyHours = 0,
    this.studyStreak = 0,
    this.longestStreak = 0,
    this.classRank = 0,
    this.classSize = 0,
    this.pushNotifications = true,
    this.emailNotifications = false,
    this.gradeUpdates = true,
    this.language = 'en',
  }) : joinDate = joinDate ?? DateTime.now();

  double get progressPercentage =>
      totalCredits == 0 ? 0 : (completedCredits / totalCredits) * 100;

  /// "12/150", or an em dash when the university hasn't published a rank.
  String get rankLabel => classRank == 0 ? '—' : '$classRank/$classSize';

  /// Initials for the avatar fallback, e.g. "Alex Rahman" -> "AR".
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      studentId: json['studentId'] ?? '',
      university: json['university'] ?? '',
      department: json['department'] ?? '',
      departmentShort: json['departmentShort'] ?? '',
      departmentCode: json['departmentCode'] ?? '',
      intake: json['intake'] ?? '',
      semester: (json['semester'] as num?)?.toInt() ?? 1,
      profileImage: json['profileImage'] ?? '',
      joinDate: json['joinDate'] != null
          ? DateTime.parse(json['joinDate']).toLocal()
          : DateTime.now(),
      currentGPA: (json['currentGPA'] as num?)?.toDouble() ?? 0.0,
      targetGPA: (json['targetGPA'] as num?)?.toDouble() ?? 4.0,
      completedCredits: (json['completedCredits'] as num?)?.toInt() ?? 0,
      totalCredits: (json['totalCredits'] as num?)?.toInt() ?? 120,
      totalStudyHours: (json['totalStudyHours'] as num?)?.toInt() ?? 0,
      studyStreak: (json['studyStreak'] as num?)?.toInt() ?? 0,
      longestStreak: (json['longestStreak'] as num?)?.toInt() ?? 0,
      classRank: (json['classRank'] as num?)?.toInt() ?? 0,
      classSize: (json['classSize'] as num?)?.toInt() ?? 0,
      pushNotifications: json['pushNotifications'] ?? true,
      emailNotifications: json['emailNotifications'] ?? false,
      gradeUpdates: json['gradeUpdates'] ?? true,
      language: json['language'] ?? 'en',
    );
  }
}
