import 'package:flutter/material.dart';

import '../models/achievement.dart';
import '../models/activity.dart';
import '../models/schedule_item.dart';
import '../services/api_service.dart';

/// Backs the three home-screen cards that used to be hardcoded: the weekly
/// class schedule, the recent-activity feed and the achievements list.
class DashboardProvider extends ChangeNotifier {
  final ApiService _api;

  DashboardProvider({ApiService? api}) : _api = api ?? ApiService() {
    loadDashboard();
  }

  List<ScheduleItem> _schedule = [];
  List<Activity> _activities = [];
  List<Achievement> _achievements = [];
  bool _isLoading = false;
  String? _error;

  List<ScheduleItem> get schedule => _schedule;
  List<Activity> get activities => _activities;
  List<Achievement> get achievements => _achievements;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get achievementPoints =>
      _achievements.fold(0, (sum, a) => sum + a.points);

  Future<void> loadDashboard() async {
    _isLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _api.getSchedule(),
        _api.getActivities(limit: 10),
        _api.getAchievements(),
      ]);
      _schedule = results[0] as List<ScheduleItem>;
      _activities = results[1] as List<Activity>;
      _achievements = results[2] as List<Achievement>;
      _error = null;
    } catch (e) {
      _error = e is ApiException ? e.message : e.toString();
      debugPrint('DashboardProvider.loadDashboard failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => loadDashboard();

  /// The activity feed changes as a side effect of other actions (finishing an
  /// assignment, opening a resource), so screens can pull just that list.
  Future<void> refreshActivities() async {
    try {
      _activities = await _api.getActivities(limit: 10);
      notifyListeners();
    } catch (e) {
      debugPrint('DashboardProvider.refreshActivities failed: $e');
    }
  }
}
