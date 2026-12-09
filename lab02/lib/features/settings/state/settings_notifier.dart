import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(this._prefs)
    : _darkMode = _prefs.getBool(_darkKey) ?? false,
      _defaultRegion = _validRegion(_prefs.getString(_regionKey)),
      _photoPath = _existing(_prefs.getString(_photoKey));

  static const regions = ['Africa', 'Americas', 'Asia', 'Europe', 'Oceania'];

  static const _darkKey = 'dark_mode';
  static const _regionKey = 'default_region';
  static const _photoKey = 'photo_path';

  final SharedPreferences _prefs;
  bool _darkMode;
  String _defaultRegion;
  String? _photoPath;

  bool get darkMode => _darkMode;
  ThemeMode get themeMode => _darkMode ? ThemeMode.dark : ThemeMode.light;
  String get defaultRegion => _defaultRegion;
  String? get photoPath => _photoPath;

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    notifyListeners();
    await _prefs.setBool(_darkKey, value);
  }

  Future<void> setDefaultRegion(String value) async {
    if (!regions.contains(value)) {
      return;
    }
    _defaultRegion = value;
    notifyListeners();
    await _prefs.setString(_regionKey, value);
  }

  Future<void> setPhotoPath(String? path) async {
    _photoPath = path;
    notifyListeners();
    if (path == null) {
      await _prefs.remove(_photoKey);
    } else {
      await _prefs.setString(_photoKey, path);
    }
  }

  static String _validRegion(String? stored) =>
      (stored != null && regions.contains(stored)) ? stored : 'Europe';

  static String? _existing(String? path) =>
      (path != null && File(path).existsSync()) ? path : null;
}
