import 'package:flutter/material.dart';

import '../models/teaching.dart';
import '../services/api_service.dart';

/// The teacher's side: the courses they teach and the gradebook for each.
class TeacherProvider extends ChangeNotifier {
  final ApiService _api;

  TeacherProvider({required ApiService api}) : _api = api {
    loadCourses();
  }

  List<TeacherCourse> _courses = [];
  final Map<int, List<RosterEntry>> _rosters = {};
  bool _isLoading = false;
  String? _error;

  List<TeacherCourse> get courses => _courses;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get totalStudents =>
      _courses.fold(0, (sum, c) => sum + c.studentCount);

  List<RosterEntry> rosterFor(int courseId) => _rosters[courseId] ?? const [];

  Future<void> loadCourses() async {
    _isLoading = true;
    notifyListeners();
    try {
      _courses = await _api.getTeacherCourses();
      _error = null;
    } catch (e) {
      _error = e is ApiException ? e.message : e.toString();
      debugPrint('TeacherProvider.loadCourses failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadRoster(int courseId) async {
    try {
      _rosters[courseId] = await _api.getCourseRoster(courseId);
      _error = null;
    } catch (e) {
      _error = e is ApiException ? e.message : e.toString();
      debugPrint('TeacherProvider.loadRoster failed: $e');
    }
    notifyListeners();
  }

  /// Posts a grade. The backend notifies the student, so nothing else to do here.
  Future<bool> setGrade(int courseId, RosterEntry entry, String grade) async {
    try {
      final updated = await _api.setGrade(entry.id, grade);
      _rosters[courseId] = [
        for (final e in rosterFor(courseId)) if (e.id == entry.id) updated else e,
      ];
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('TeacherProvider.setGrade failed: $e');
      return false;
    }
  }

  Future<void> refresh() async {
    await loadCourses();
    for (final courseId in _rosters.keys.toList()) {
      await loadRoster(courseId);
    }
  }
}
