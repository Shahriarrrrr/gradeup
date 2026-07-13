import 'dart:async';

import 'package:flutter/material.dart';

import '../models/resource.dart';
import '../services/api_service.dart';

/// Owns the resource library: the filtered list the "All" tab shows, plus the
/// bookmarked / downloaded / recently-opened lists behind the other tabs.
///
/// Search and subject filtering run on the server (`?search=`, `?subject=`), so
/// the list is never filtered against a stale local copy.
class ResourceProvider extends ChangeNotifier {
  final ApiService _api;

  ResourceProvider({ApiService? api}) : _api = api ?? ApiService() {
    loadResources();
  }

  List<Resource> _resources = [];
  List<Resource> _all = []; // unfiltered, so the subject counts stay stable
  List<Resource> _bookmarked = [];
  List<Resource> _downloaded = [];
  List<Resource> _recent = [];

  String _subject = 'All';
  String _search = '';
  bool _isLoading = false;
  String? _error;
  Timer? _debounce;

  List<Resource> get resources => _resources;
  List<Resource> get bookmarked => _bookmarked;
  List<Resource> get downloaded => _downloaded;
  List<Resource> get recent => _recent;
  String get subject => _subject;
  String get search => _search;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Resource counts per subject, for the "Browse by Subject" tiles. Counted
  /// against the whole library, so selecting one subject doesn't zero the rest.
  Map<String, int> get countsBySubject {
    final counts = <String, int>{};
    for (final r in _all) {
      counts[r.subject] = (counts[r.subject] ?? 0) + 1;
    }
    return counts;
  }

  Future<void> loadResources() async {
    _isLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _api.getResources(subject: _subject, search: _search),
        _api.getResources(bookmarked: true),
        _api.getResources(downloaded: true),
        _api.getResources(recent: true),
        _api.getResources(),
      ]);
      _resources = results[0];
      _bookmarked = results[1];
      _downloaded = results[2];
      _recent = results[3];
      _all = results[4];
      _error = null;
    } catch (e) {
      _error = e is ApiException ? e.message : e.toString();
      debugPrint('ResourceProvider.loadResources failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => loadResources();

  /// Called on every keystroke; coalesced so we issue one request per pause.
  void setSearch(String query) {
    _search = query;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), loadResources);
    notifyListeners();
  }

  Future<void> setSubject(String subject) async {
    _subject = subject;
    await loadResources();
  }

  Future<void> clearFilters() async {
    _subject = 'All';
    _search = '';
    await loadResources();
  }

  Future<void> toggleBookmark(Resource resource) async {
    final id = resource.id;
    if (id == null) return;
    try {
      _replace(await _api.toggleBookmark(id));
      await _refreshTabs();
    } catch (e) {
      debugPrint('ResourceProvider.toggleBookmark failed: $e');
    }
  }

  Future<void> toggleDownload(Resource resource) async {
    final id = resource.id;
    if (id == null) return;
    try {
      _replace(await _api.toggleDownload(id));
      await _refreshTabs();
    } catch (e) {
      debugPrint('ResourceProvider.toggleDownload failed: $e');
    }
  }

  /// Marks a resource as opened so it shows up under "Recent".
  Future<void> open(Resource resource) async {
    final id = resource.id;
    if (id == null) return;
    try {
      _replace(await _api.openResource(id));
      await _refreshTabs();
    } catch (e) {
      debugPrint('ResourceProvider.open failed: $e');
    }
  }

  Future<bool> addResource(Resource resource) async {
    try {
      await _api.createResource(resource);
      await loadResources();
      return true;
    } catch (e) {
      debugPrint('ResourceProvider.addResource failed: $e');
      return false;
    }
  }

  Future<bool> deleteResource(Resource resource) async {
    final id = resource.id;
    if (id == null) return false;
    try {
      await _api.deleteResource(id);
      await loadResources();
      return true;
    } catch (e) {
      debugPrint('ResourceProvider.deleteResource failed: $e');
      return false;
    }
  }

  void _replace(Resource updated) {
    _resources = [
      for (final r in _resources) if (r.id == updated.id) updated else r,
    ];
    notifyListeners();
  }

  Future<void> _refreshTabs() async {
    try {
      final results = await Future.wait([
        _api.getResources(bookmarked: true),
        _api.getResources(downloaded: true),
        _api.getResources(recent: true),
      ]);
      _bookmarked = results[0];
      _downloaded = results[1];
      _recent = results[2];
      notifyListeners();
    } catch (e) {
      debugPrint('ResourceProvider._refreshTabs failed: $e');
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
