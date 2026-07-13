import 'package:flutter/material.dart';

import '../models/assignment.dart';
import '../models/course.dart';
import '../models/semester_record.dart';
import '../models/student_profile.dart';
import '../models/teaching.dart';
import '../services/api_service.dart';

/// Owns the academic core: the student profile, courses, assignments and the
/// semester history that drives the GPA charts. Everything comes from the API —
/// there is no bundled demo data, so a failure surfaces as [error] instead of
/// silently rendering fake numbers.
class StudentProvider extends ChangeNotifier {
  final ApiService _api;

  StudentProvider({ApiService? api}) : _api = api ?? ApiService() {
    loadData();
  }

  StudentProfile _profile = StudentProfile();
  List<Course> _courses = [];
  List<Assignment> _assignments = [];
  List<SemesterRecord> _semesters = [];
  List<CatalogCourse> _catalog = [];
  bool _isLoading = false;
  String? _error;

  StudentProfile get profile => _profile;
  List<Course> get courses => _courses;
  List<Assignment> get assignments => _assignments;
  List<SemesterRecord> get semesters => _semesters;

  /// The shared course catalogue, for the "add course" picker. Enrolling means
  /// pointing at a catalogue entry, so a student can't invent a course code.
  List<CatalogCourse> get catalog => _catalog;

  /// Catalogue entries the student isn't already enrolled in.
  List<CatalogCourse> get enrollableCourses {
    final taken = _courses.map((c) => c.code).toSet();
    return _catalog.where((c) => !taken.contains(c.code)).toList();
  }

  bool get isLoading => _isLoading;
  String? get error => _error;

  double get currentGPA => _profile.currentGPA;
  double get targetGPA => _profile.targetGPA;
  int get completedCredits => _profile.completedCredits;
  int get totalCredits => _profile.totalCredits;
  int get studyStreak => _profile.studyStreak;
  int get longestStreak => _profile.longestStreak;
  double get progressPercentage => _profile.progressPercentage;

  /// GPA per semester, oldest first — the series behind both GPA charts.
  List<double> get gpaHistory => _semesters.map((s) => s.gpa).toList();

  /// Axis labels matching [gpaHistory].
  List<String> get semesterLabels =>
      _semesters.map((s) => s.shortName).toList();

  /// The most recent semester's GPA (the "This Semester" figure).
  double get latestSemesterGPA =>
      _semesters.isEmpty ? _profile.currentGPA : _semesters.last.gpa;

  /// Change versus the previous semester, e.g. +0.10. Null when unknowable.
  double? get gpaTrend {
    if (_semesters.length < 2) return null;
    return _semesters.last.gpa - _semesters[_semesters.length - 2].gpa;
  }

  double get highestGPA => _semesters.isEmpty
      ? _profile.currentGPA
      : _semesters.map((s) => s.gpa).reduce((a, b) => a > b ? a : b);

  /// Total growth from the first recorded semester to the latest.
  double? get gpaGrowth {
    if (_semesters.length < 2) return null;
    return _semesters.last.gpa - _semesters.first.gpa;
  }

  /// The current-semester courses with the best and worst grades. Used for the
  /// "Insights" card — derived from real grades, not hardcoded subjects.
  Course? get strongestCourse {
    if (_courses.isEmpty) return null;
    return _courses.reduce((a, b) => a.gradePoints >= b.gradePoints ? a : b);
  }

  Course? get weakestCourse {
    if (_courses.isEmpty) return null;
    return _courses.reduce((a, b) => a.gradePoints <= b.gradePoints ? a : b);
  }

  /// Assignments that are not finished yet, soonest deadline first.
  List<Assignment> get upcomingAssignments {
    final open = _assignments.where((a) => !a.isCompleted).toList();
    open.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return open;
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _api.getProfile(),
        _api.getCourses(),
        _api.getAssignments(),
        _api.getSemesters(),
      ]);

      _profile = results[0] as StudentProfile;
      _courses = results[1] as List<Course>;
      _assignments = results[2] as List<Assignment>;
      _semesters = results[3] as List<SemesterRecord>;
      _error = null;
    } catch (e) {
      _error = e is ApiException ? e.message : e.toString();
      debugPrint('StudentProvider.loadData failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => loadData();

  /// Loaded lazily — only the course screen needs it.
  Future<void> loadCatalog() async {
    if (_catalog.isNotEmpty) return;
    try {
      _catalog = await _api.getCatalog();
      notifyListeners();
    } catch (e) {
      debugPrint('StudentProvider.loadCatalog failed: $e');
    }
  }

  // --- Profile -------------------------------------------------------------

  /// Persists [fields] (camelCase API keys) and adopts the server's response.
  Future<bool> updateProfile(Map<String, dynamic> fields) async {
    try {
      _profile = await _api.updateProfile(fields);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e is ApiException ? e.message : e.toString();
      debugPrint('StudentProvider.updateProfile failed: $e');
      notifyListeners();
      return false;
    }
  }

  // --- Courses -------------------------------------------------------------

  Future<bool> addCourse(Course course) async {
    try {
      _courses = [..._courses, await _api.createCourse(course)];
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('StudentProvider.addCourse failed: $e');
      return false;
    }
  }

  Future<bool> updateCourse(Course course, Map<String, dynamic> fields) async {
    final id = course.id;
    if (id == null) return false;
    try {
      final updated = await _api.updateCourse(id, fields);
      _courses = [
        for (final c in _courses) if (c.id == id) updated else c,
      ];
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('StudentProvider.updateCourse failed: $e');
      return false;
    }
  }

  Future<bool> deleteCourse(Course course) async {
    final id = course.id;
    if (id == null) return false;
    try {
      await _api.deleteCourse(id);
      _courses = _courses.where((c) => c.id != id).toList();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('StudentProvider.deleteCourse failed: $e');
      return false;
    }
  }

  // --- Assignments ---------------------------------------------------------

  Future<bool> addAssignment(Assignment assignment) async {
    try {
      _assignments = [..._assignments, await _api.createAssignment(assignment)]
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('StudentProvider.addAssignment failed: $e');
      return false;
    }
  }

  /// Moves an assignment to [status] ("Not Started" / "In Progress" / "Completed").
  Future<bool> setAssignmentStatus(Assignment assignment, String status) async {
    final id = assignment.id;
    if (id == null) return false;

    // Optimistic: reflect the tap immediately, roll back if the server rejects it.
    final previous = _assignments;
    _assignments = [
      for (final a in _assignments)
        if (a.id == id) a.copyWith(status: status) else a,
    ];
    notifyListeners();

    try {
      final updated = await _api.updateAssignment(id, {'status': status});
      _assignments = [
        for (final a in _assignments) if (a.id == id) updated else a,
      ];
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('StudentProvider.setAssignmentStatus failed: $e');
      _assignments = previous;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAssignment(Assignment assignment) async {
    final id = assignment.id;
    if (id == null) return false;
    try {
      await _api.deleteAssignment(id);
      _assignments = _assignments.where((a) => a.id != id).toList();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('StudentProvider.deleteAssignment failed: $e');
      return false;
    }
  }
}
