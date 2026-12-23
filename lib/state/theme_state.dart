
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeState extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.light;
  String _lastCategory = 'semua';

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;
  String get lastCategory => _lastCategory;

  ThemeState() {
    _loadPreferences();
  }

  // =========================
  // LOAD PREFERENCES
  // =========================

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    final isDark = prefs.getBool('dark_mode') ?? false;
    _lastCategory = prefs.getString('last_category') ?? 'semua';

    _mode = isDark ? ThemeMode.dark : ThemeMode.light;

    notifyListeners();
  }

  // =========================
  // THEME
  // =========================

  Future<void> setDark(bool value) async {
    _mode = value ? ThemeMode.dark : ThemeMode.light;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);

    notifyListeners();
  }

  Future<void> toggleTheme() async {
    await setDark(!isDark);
  }

  // =========================
  // LAST CATEGORY
  // =========================

  Future<void> setLastCategory(String category) async {
    _lastCategory = category;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_category', category);

    notifyListeners();
  }
}
