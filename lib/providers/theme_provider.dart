import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists dark mode preference across app restarts using
/// shared_preferences, lifted to the top of the widget tree via
/// MaterialApp — same pattern used in the earlier Flutter coursework.
class ThemeProvider extends ChangeNotifier {
  static const _key = 'isDarkMode';
  bool isDarkMode = false;

  ThemeProvider() {
    _loadPreference();
  }

  ThemeMode get themeMode => isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> _loadPreference() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode = prefs.getBool(_key) ?? false;
    notifyListeners();
  }

  Future<void> toggleDarkMode(bool value) async {
    isDarkMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}
