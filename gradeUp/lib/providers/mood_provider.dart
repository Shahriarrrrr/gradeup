import 'package:flutter/material.dart';

import '../models/mood.dart';
import '../services/api_service.dart';

class MoodProvider extends ChangeNotifier {
  final ApiService _api;

  MoodProvider({ApiService? api}) : _api = api ?? ApiService() {
    loadMoods();
  }

  List<MoodEntry> _moodHistory = [];
  bool _isLoading = false;
  String? _error;

  List<MoodEntry> get moodHistory => _moodHistory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// The most recently logged mood, or 'good' before anything is logged.
  String get currentMood =>
      _moodHistory.isEmpty ? 'good' : _moodHistory.last.mood;

  MoodEntry? get latestEntry =>
      _moodHistory.isEmpty ? null : _moodHistory.last;

  Future<void> loadMoods() async {
    _isLoading = true;
    notifyListeners();
    try {
      _moodHistory = await _api.getMoods();
      _error = null;
    } catch (e) {
      _error = e is ApiException ? e.message : e.toString();
      debugPrint('MoodProvider.loadMoods failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => loadMoods();

  /// Records the mood on the server, then adopts the saved entry.
  Future<bool> updateMood(String mood, String notes) async {
    try {
      final saved = await _api.createMood(mood, notes.isEmpty ? null : notes);
      _moodHistory = [..._moodHistory, saved];
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e is ApiException ? e.message : e.toString();
      debugPrint('MoodProvider.updateMood failed: $e');
      notifyListeners();
      return false;
    }
  }
}
