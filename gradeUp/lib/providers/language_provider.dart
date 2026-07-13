import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  String _currentLanguage = 'en';
  bool _isDarkMode = false;
  
  String get currentLanguage => _currentLanguage;
  bool get isDarkMode => _isDarkMode;
  
  bool get isBangla => _currentLanguage == 'bn';
  bool get isEnglish => _currentLanguage == 'en';

  LanguageProvider() {
    _loadPreferences();
  }

  // Load saved preferences
  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _currentLanguage = prefs.getString('language') ?? 'en';
      _isDarkMode = prefs.getBool('isDarkMode') ?? false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading language preferences: $e');
    }
  }

  // Save preferences
  Future<void> _savePreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language', _currentLanguage);
      await prefs.setBool('isDarkMode', _isDarkMode);
    } catch (e) {
      debugPrint('Error saving language preferences: $e');
    }
  }

  // Toggle between Bangla and English
  Future<void> toggleLanguage() async {
    _currentLanguage = _currentLanguage == 'en' ? 'bn' : 'en';
    await _savePreferences();
    notifyListeners();
  }

  // Set specific language
  Future<void> setLanguage(String languageCode) async {
    if (languageCode == 'en' || languageCode == 'bn') {
      _currentLanguage = languageCode;
      await _savePreferences();
      notifyListeners();
    }
  }

  // Toggle dark mode
  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    await _savePreferences();
    notifyListeners();
  }

  // Set dark mode
  Future<void> setDarkMode(bool isDark) async {
    _isDarkMode = isDark;
    await _savePreferences();
    notifyListeners();
  }

  // Get localized string
  String getString(Map<String, String> stringMap) {
    return stringMap[_currentLanguage] ?? stringMap['en'] ?? '';
  }

  // Get localized string from list
  String getStringFromList(Map<String, List<String>> stringMap, int index) {
    final list = stringMap[_currentLanguage] ?? stringMap['en'] ?? [];
    return index < list.length ? list[index] : '';
  }
}