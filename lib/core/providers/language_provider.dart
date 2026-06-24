import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  static const String _key = 'selected_language';

  Locale _locale = const Locale('en');

  Locale get locale => _locale;
  bool get isUrdu => _locale.languageCode == 'ur';

  /// Call once at app startup to restore saved language
  Future<void> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key) ?? 'en';
    _locale = Locale(saved);
    notifyListeners();
  }

  /// Switch to English
  Future<void> setEnglish() async {
    await _setLocale('en');
  }

  /// Switch to Urdu
  Future<void> setUrdu() async {
    await _setLocale('ur');
  }

  /// Toggle between English and Urdu
  Future<void> toggle() async {
    await _setLocale(isUrdu ? 'en' : 'ur');
  }

  Future<void> _setLocale(String code) async {
    _locale = Locale(code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
    notifyListeners();
  }
}
