import 'package:flutter/material.dart';

/// Global light/dark switch, provided above MaterialApp in main.dart.
class ThemeController extends ChangeNotifier {
  bool _isDark = false;

  bool get isDark => _isDark;
  ThemeMode get mode => _isDark ? ThemeMode.dark : ThemeMode.light;

  // TODO(offline): remember the choice after a restart. Load and save the
  // 'dark_mode' key with LocalDatabase.getSetting / setSetting.
  void setDark(bool value) {
    if (value == _isDark) return;
    _isDark = value;
    notifyListeners();
  }
}

ThemeData buildTheme(Brightness brightness) {
  return ThemeData(
    colorSchemeSeed: Colors.teal,
    brightness: brightness,
    useMaterial3: true,
  );
}
