import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_user.dart';
import '../services/api_service.dart';

/// Owns the session: the DRF token, who it belongs to, and which home screen
/// the app should show. The token is persisted, so a restart stays logged in.
class AuthProvider extends ChangeNotifier {
  static const _tokenKey = 'auth_token';

  final ApiService _api;

  AuthProvider({ApiService? api}) : _api = api ?? ApiService() {
    _restore();
  }

  ApiService get api => _api;

  AuthUser? _user;
  String? _token;
  bool _isRestoring = true;
  bool _isSubmitting = false;
  String? _error;

  AuthUser? get user => _user;
  String? get token => _token;

  /// True until the saved token has been checked — show a splash while it is.
  bool get isRestoring => _isRestoring;
  bool get isSubmitting => _isSubmitting;
  String? get error => _error;
  bool get isLoggedIn => _token != null && _user != null;

  /// Reads the saved token and confirms it is still valid server-side. A token
  /// invalidated by a logout elsewhere is discarded rather than trusted.
  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_tokenKey);
      if (saved != null && saved.isNotEmpty) {
        _api.token = saved;
        _user = await _api.me();
        _token = saved;
      }
    } catch (e) {
      debugPrint('AuthProvider._restore failed, signing out: $e');
      _api.token = null;
      _token = null;
      _user = null;
      await _clearSavedToken();
    } finally {
      _isRestoring = false;
      notifyListeners();
    }
  }

  Future<bool> login(String username, String password) async {
    _isSubmitting = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _api.login(username.trim(), password);
      _token = result.token;
      _user = result.user;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, result.token);
      return true;
    } catch (e) {
      _error = e is ApiException
          ? (e.isUnauthorized
              ? 'Incorrect ID/username or password.'
              : 'Could not reach the server. Is the backend running?')
          : e.toString();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      await _api.logout();
    } catch (e) {
      // The token is gone locally either way; a dead session must not trap the user.
      debugPrint('AuthProvider.logout: server call failed: $e');
    }
    _token = null;
    _user = null;
    _error = null;
    await _clearSavedToken();
    notifyListeners();
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<void> _clearSavedToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
    } catch (e) {
      debugPrint('AuthProvider: could not clear the saved token: $e');
    }
  }
}
