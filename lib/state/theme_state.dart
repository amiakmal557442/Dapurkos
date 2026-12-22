import 'package:flutter/material.dart';

class ThemeState extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.light;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  void setDark(bool value) {
    final newMode = value ? ThemeMode.dark : ThemeMode.light;
    if (newMode == _mode) return;

    _mode = newMode;
    notifyListeners();
  }

  void toggle() {
    setDark(!isDark);
  }
}
