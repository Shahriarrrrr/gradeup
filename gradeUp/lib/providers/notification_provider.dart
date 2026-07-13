import 'package:flutter/material.dart';

import '../models/app_notification.dart';
import '../services/api_service.dart';

/// Backs the bell in the home app bar. The badge count is the number of unread
/// notifications the server actually has — it used to be the literal "3".
class NotificationProvider extends ChangeNotifier {
  final ApiService _api;

  NotificationProvider({ApiService? api}) : _api = api ?? ApiService() {
    loadNotifications();
  }

  List<AppNotification> _notifications = [];
  bool _isLoading = false;
  String? _error;

  List<AppNotification> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> loadNotifications() async {
    _isLoading = true;
    notifyListeners();
    try {
      _notifications = await _api.getNotifications();
      _error = null;
    } catch (e) {
      _error = e is ApiException ? e.message : e.toString();
      debugPrint('NotificationProvider.loadNotifications failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => loadNotifications();

  Future<void> markRead(AppNotification notification) async {
    final id = notification.id;
    if (id == null || notification.isRead) return;
    try {
      final updated = await _api.markNotificationRead(id);
      _notifications = [
        for (final n in _notifications) if (n.id == id) updated else n,
      ];
      notifyListeners();
    } catch (e) {
      debugPrint('NotificationProvider.markRead failed: $e');
    }
  }

  Future<void> markAllRead() async {
    try {
      await _api.markAllNotificationsRead();
      await loadNotifications();
    } catch (e) {
      debugPrint('NotificationProvider.markAllRead failed: $e');
    }
  }
}
